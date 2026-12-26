import '../../domain/enums/app_enums.dart';
import '../../domain/models/finishx_course.dart';
import '../../domain/models/user_course_progress.dart';
import '../datasources/course_catalogue_data.dart';
import '../datasources/local_storage_datasource.dart';
import 'sync_repository.dart';

class CourseRepository {
  CourseRepository({
    required LocalStorageDataSource storage,
    required SyncRepository syncRepository,
  }) : _storage = storage,
       _syncRepository = syncRepository;

  final LocalStorageDataSource _storage;
  final SyncRepository _syncRepository;

  List<FinishXCourse> getAllCourses() => kFinishXCourseCatalogue;

  FinishXCourse? getCourseById(String? courseId) {
    if (courseId == null || courseId.trim().isEmpty) return null;
    for (final c in kFinishXCourseCatalogue) {
      if (c.id == courseId) return c;
    }
    return null;
  }

  /// Finds recommended courses tailored to an active [JourneyCategory] or
  /// featured courses across the FinishX catalogue.
  List<FinishXCourse> getRecommendedForJourney({
    JourneyCategory? activeCategory,
    String? linkedCourseId,
    int limit = 4,
  }) {
    final followed = getProgressMap();
    final results = <FinishXCourse>[];
    final seen = <String>{};

    void addCourse(FinishXCourse? c) {
      if (c != null && seen.add(c.id)) {
        results.add(c);
      }
    }

    // 1. Linked course on active journey first
    if (linkedCourseId != null) {
      addCourse(getCourseById(linkedCourseId));
    }

    // 2. Actively followed courses
    for (final entry in followed.values) {
      if (entry.isFollowing) {
        addCourse(getCourseById(entry.courseId));
      }
      if (results.length >= limit) return results.take(limit).toList();
    }

    // 3. Featured courses matching the user's active journey category
    if (activeCategory != null) {
      for (final c in kFinishXCourseCatalogue) {
        if (c.isFeatured && c.journeyCategory == activeCategory) {
          addCourse(c);
          if (results.length >= limit) return results.take(limit).toList();
        }
      }
      for (final c in kFinishXCourseCatalogue) {
        if (c.journeyCategory == activeCategory) {
          addCourse(c);
          if (results.length >= limit) return results.take(limit).toList();
        }
      }
    }

    // 4. Fill remaining slots with flagship featured courses across domains
    for (final c in kFinishXCourseCatalogue) {
      if (c.isFeatured) {
        addCourse(c);
        if (results.length >= limit) return results.take(limit).toList();
      }
    }

    return results.take(limit).toList();
  }

  Map<String, UserCourseProgress> getProgressMap() {
    final rawList = _storage.readList(LocalStorageDataSource.keyCourseProgress);
    final map = <String, UserCourseProgress>{};
    for (final json in rawList) {
      final item = UserCourseProgress.fromJson(json);
      map[item.courseId] = item;
    }
    return map;
  }

  List<String> getRecentCourseIds() {
    final raw = _storage.readList(LocalStorageDataSource.keyRecentCourseIds);
    return raw.map((e) => e['id'] as String?).whereType<String>().toList();
  }

  Future<List<String>> recordCourseViewed(String courseId) async {
    final current = getRecentCourseIds()..remove(courseId);
    final updated = [courseId, ...current].take(16).toList();
    await _storage.writeList(
      LocalStorageDataSource.keyRecentCourseIds,
      updated.map((id) => {'id': id}).toList(),
    );
    return updated;
  }

  Future<Map<String, UserCourseProgress>> setFollowing({
    required String courseId,
    required bool isFollowing,
    required DateTime now,
  }) async {
    final map = getProgressMap();
    final existing = map[courseId];
    if (existing != null) {
      map[courseId] = existing.copyWith(
        isFollowing: isFollowing,
        lastUpdatedAt: now,
      );
    } else if (isFollowing) {
      map[courseId] = UserCourseProgress(
        courseId: courseId,
        isFollowing: true,
        startedAt: now,
        lastUpdatedAt: now,
      );
    }

    await _persistMap(map);
    await _syncRepository.enqueueMutation(
      entityType: 'course_progress',
      entityId: courseId,
      operation: isFollowing ? 'course.follow' : 'course.unfollow',
      now: now,
    );
    return map;
  }

  Future<Map<String, UserCourseProgress>> toggleWeekCompleted({
    required String courseId,
    required int weekNumber,
    required DateTime now,
  }) async {
    final map = getProgressMap();
    final existing =
        map[courseId] ??
        UserCourseProgress(
          courseId: courseId,
          isFollowing: true,
          startedAt: now,
          lastUpdatedAt: now,
        );

    final weeks = Set<int>.from(existing.completedWeeks);
    final isNowCompleted = !weeks.contains(weekNumber);
    if (isNowCompleted) {
      weeks.add(weekNumber);
    } else {
      weeks.remove(weekNumber);
    }

    final sortedWeeks = weeks.toList()..sort();
    map[courseId] = existing.copyWith(
      isFollowing: true,
      completedWeeks: sortedWeeks,
      lastUpdatedAt: now,
    );

    await _persistMap(map);
    await _syncRepository.enqueueMutation(
      entityType: 'course_progress',
      entityId: '$courseId:week-$weekNumber',
      operation: isNowCompleted
          ? 'course.week_completed'
          : 'course.week_uncompleted',
      now: now,
    );
    return map;
  }

  Future<Map<String, UserCourseProgress>>
  saveWeekReflectionAndMarkPromptShared({
    required String courseId,
    required int weekNumber,
    String? reflectionText,
    bool markPromptShared = true,
    required DateTime now,
  }) async {
    final map = getProgressMap();
    final existing =
        map[courseId] ??
        UserCourseProgress(
          courseId: courseId,
          isFollowing: true,
          startedAt: now,
          lastUpdatedAt: now,
        );

    final reflections = Map<int, String>.from(existing.weekReflections);
    if (reflectionText != null && reflectionText.trim().isNotEmpty) {
      reflections[weekNumber] = reflectionText.trim();
    }

    final shared = Set<int>.from(existing.sharedPromptWeeks);
    if (markPromptShared) {
      shared.add(weekNumber);
    }

    map[courseId] = existing.copyWith(
      isFollowing: true,
      weekReflections: reflections,
      sharedPromptWeeks: shared.toList()..sort(),
      lastUpdatedAt: now,
    );

    await _persistMap(map);
    return map;
  }

  Future<void> _persistMap(Map<String, UserCourseProgress> map) async {
    final list = map.values.map((e) => e.toJson()).toList();
    await _storage.writeList(LocalStorageDataSource.keyCourseProgress, list);
  }
}
