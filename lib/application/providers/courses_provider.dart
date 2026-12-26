import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/course_repository.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/finishx_course.dart';
import '../../domain/models/journey.dart';
import '../../domain/models/learning_resource.dart';
import '../../domain/models/user_course_progress.dart';
import 'app_providers.dart';

enum CourseDiscoveryChip {
  featured('Featured', '🔥'),
  popular('Popular', '☆'),
  recent('Recent', '🕒'),
  myCourses('My Courses', '✓'),
  all('All', '✦');

  const CourseDiscoveryChip(this.label, this.symbol);
  final String label;
  final String symbol;
}

class ActiveCourseDiscussionContext {
  const ActiveCourseDiscussionContext({
    required this.course,
    required this.week,
    this.progress,
  });

  final FinishXCourse course;
  final CourseWeekBreakdown week;
  final UserCourseProgress? progress;
}

class CoursesState {
  const CoursesState({
    required this.allCourses,
    required this.progressMap,
    required this.recentCourseIds,
    this.searchQuery = '',
    this.selectedCategory = FinishXCourseCategories.all,
    this.activeChip = CourseDiscoveryChip.featured,
    this.costTierFilter,
    this.levelFilter,
  });

  final List<FinishXCourse> allCourses;
  final Map<String, UserCourseProgress> progressMap;
  final List<String> recentCourseIds;
  final String searchQuery;
  final String selectedCategory;
  final CourseDiscoveryChip activeChip;
  final String? costTierFilter;
  final String? levelFilter;

  UserCourseProgress? progressFor(String courseId) => progressMap[courseId];

  bool isFollowing(String courseId) =>
      progressMap[courseId]?.isFollowing ?? false;

  List<FinishXCourse> get followedCourses {
    final items = <FinishXCourse>[];
    for (final c in allCourses) {
      if (progressMap[c.id]?.isFollowing == true) {
        items.add(c);
      }
    }
    items.sort((a, b) {
      final aDate =
          progressMap[a.id]?.lastUpdatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          progressMap[b.id]?.lastUpdatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return items;
  }

  List<FinishXCourse> get filteredCourses {
    final query = searchQuery.trim().toLowerCase();
    final hasSearchOrCategory =
        query.isNotEmpty ||
        selectedCategory != FinishXCourseCategories.all ||
        costTierFilter != null ||
        levelFilter != null;

    Iterable<FinishXCourse> list = allCourses;

    // Filter by category
    if (selectedCategory != FinishXCourseCategories.all) {
      list = list.where((c) => c.category == selectedCategory);
    }

    // Filter by cost tier
    if (costTierFilter != null && costTierFilter!.isNotEmpty) {
      list = list.where((c) => c.costTier == costTierFilter);
    }

    // Filter by level
    if (levelFilter != null && levelFilter!.isNotEmpty) {
      list = list.where(
        (c) => c.level.toLowerCase().contains(levelFilter!.toLowerCase()),
      );
    }

    // Filter by search query across title, provider, category, bestFor, and weekly topics
    if (query.isNotEmpty) {
      list = list.where((c) {
        if (c.title.toLowerCase().contains(query)) return true;
        if (c.provider.toLowerCase().contains(query)) return true;
        if (c.category.toLowerCase().contains(query)) return true;
        if (c.bestFor.toLowerCase().contains(query)) return true;
        if (c.id.toLowerCase().contains(query)) return true;
        return c.weeklyBreakdowns.any(
          (w) =>
              w.topicsCovered.toLowerCase().contains(query) ||
              w.progressBoardLabel.toLowerCase().contains(query),
        );
      });
    }

    // Apply chip filter / sorting
    switch (activeChip) {
      case CourseDiscoveryChip.myCourses:
        return list.where((c) => isFollowing(c.id)).toList();
      case CourseDiscoveryChip.recent:
        final byId = {for (final c in list) c.id: c};
        final recent = <FinishXCourse>[];
        for (final id in recentCourseIds) {
          final match = byId[id];
          if (match != null) recent.add(match);
        }
        if (recent.isNotEmpty) return recent;
        return list.take(20).toList();
      case CourseDiscoveryChip.featured:
        if (hasSearchOrCategory) {
          final results = list.toList();
          results.sort((a, b) {
            if (a.isFeatured != b.isFeatured) return a.isFeatured ? -1 : 1;
            return a.id.compareTo(b.id);
          });
          return results;
        }
        return list.where((c) => c.isFeatured).toList();
      case CourseDiscoveryChip.popular:
        if (hasSearchOrCategory) {
          final results = list.toList();
          results.sort((a, b) {
            if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1;
            return a.id.compareTo(b.id);
          });
          return results;
        }
        return list.where((c) => c.isPopular).toList();
      case CourseDiscoveryChip.all:
        return list.toList();
    }
  }

  /// Resolves the active FinishX course and current week's auto discussion prompt
  /// for the user's open journey or most recently tracked course.
  ActiveCourseDiscussionContext? activeDiscussionPromptFor(
    Journey? openJourney,
  ) {
    FinishXCourse? targetCourse;
    final linkedId = openJourney?.resource.courseId;
    if (linkedId != null) {
      for (final c in allCourses) {
        if (c.id == linkedId) {
          targetCourse = c;
          break;
        }
      }
    }
    targetCourse ??= followedCourses.isNotEmpty ? followedCourses.first : null;
    if (targetCourse == null || targetCourse.weeklyBreakdowns.isEmpty) {
      return null;
    }

    final prog = progressMap[targetCourse.id];
    final currentWeekNum =
        prog?.currentWeekForTotal(targetCourse.totalWeeks) ?? 1;
    final week = targetCourse.weeklyBreakdowns.firstWhere(
      (w) => w.weekNumber == currentWeekNum,
      orElse: () => targetCourse!.weeklyBreakdowns.first,
    );

    return ActiveCourseDiscussionContext(
      course: targetCourse,
      week: week,
      progress: prog,
    );
  }

  CoursesState copyWith({
    List<FinishXCourse>? allCourses,
    Map<String, UserCourseProgress>? progressMap,
    List<String>? recentCourseIds,
    String? searchQuery,
    String? selectedCategory,
    CourseDiscoveryChip? activeChip,
    String? costTierFilter,
    bool clearCostTier = false,
    String? levelFilter,
    bool clearLevel = false,
  }) {
    return CoursesState(
      allCourses: allCourses ?? this.allCourses,
      progressMap: progressMap ?? this.progressMap,
      recentCourseIds: recentCourseIds ?? this.recentCourseIds,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      activeChip: activeChip ?? this.activeChip,
      costTierFilter: clearCostTier
          ? null
          : (costTierFilter ?? this.costTierFilter),
      levelFilter: clearLevel ? null : (levelFilter ?? this.levelFilter),
    );
  }
}

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository(
    storage: ref.watch(localStorageProvider),
    syncRepository: ref.watch(syncRepositoryProvider),
  );
});

class CoursesController extends StateNotifier<CoursesState> {
  CoursesController(this._ref)
    : super(
        CoursesState(
          allCourses: _ref.read(courseRepositoryProvider).getAllCourses(),
          progressMap: _ref.read(courseRepositoryProvider).getProgressMap(),
          recentCourseIds: _ref
              .read(courseRepositoryProvider)
              .getRecentCourseIds(),
        ),
      );

  final Ref _ref;

  CourseRepository get _repo => _ref.read(courseRepositoryProvider);
  DateTime _now() => _ref.read(clockProvider)();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSelectedCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void reloadFromStorage() {
    state = CoursesState(
      allCourses: _repo.getAllCourses(),
      progressMap: _repo.getProgressMap(),
      recentCourseIds: _repo.getRecentCourseIds(),
    );
  }

  void setActiveChip(CourseDiscoveryChip chip) {
    state = state.copyWith(activeChip: chip);
  }

  void setAdvancedFilters({String? costTier, String? level}) {
    state = state.copyWith(
      costTierFilter: costTier,
      clearCostTier: costTier == null || costTier.isEmpty,
      levelFilter: level,
      clearLevel: level == null || level.isEmpty,
    );
  }

  void resetFilters() {
    state = state.copyWith(
      searchQuery: '',
      selectedCategory: FinishXCourseCategories.all,
      activeChip: CourseDiscoveryChip.all,
      clearCostTier: true,
      clearLevel: true,
    );
  }

  Future<void> recordCourseViewed(String courseId) async {
    final recent = await _repo.recordCourseViewed(courseId);
    state = state.copyWith(recentCourseIds: recent);
  }

  Future<void> setFollowing(
    FinishXCourse course, {
    required bool isFollowing,
  }) async {
    final now = _now();
    final updated = await _repo.setFollowing(
      courseId: course.id,
      isFollowing: isFollowing,
      now: now,
    );
    state = state.copyWith(progressMap: updated);
    _ref.read(syncControllerProvider.notifier).refresh();

    if (isFollowing && course.weeklyBreakdowns.isNotEmpty) {
      final user = _ref.read(authControllerProvider).user;
      if (user != null) {
        final firstWeek = course.weeklyBreakdowns.first;
        await _ref
            .read(groupControllerProvider.notifier)
            .publishMilestone(
              user: user,
              type: FeedActivityType.progressShared,
              message:
                  '${user.firstName} started tracking "${course.title}" on FinishX.',
              detailText:
                  'Week 1 Prompt (${firstWeek.progressBoardLabel}): ${firstWeek.discussionPrompt}',
              now: now,
            );
      }
    }
  }

  Future<void> linkCourseToActiveJourney(FinishXCourse course) async {
    await setFollowing(course, isFollowing: true);
    final updatedResource = LearningResource(
      type: course.resourceType,
      name: '${course.shortProvider} · ${course.title}',
      url: course.courseUrl,
      courseId: course.id,
    );
    await _ref
        .read(journeyWorkspaceProvider.notifier)
        .updateJourneyResource(updatedResource);
  }

  Future<bool> toggleWeekCompleted({
    required FinishXCourse course,
    required CourseWeekBreakdown week,
  }) async {
    final now = _now();
    final wasCompleted =
        state.progressMap[course.id]?.isWeekCompleted(week.weekNumber) ?? false;
    final updated = await _repo.toggleWeekCompleted(
      courseId: course.id,
      weekNumber: week.weekNumber,
      now: now,
    );
    state = state.copyWith(progressMap: updated);
    _ref.read(syncControllerProvider.notifier).refresh();

    final isNowCompleted = !wasCompleted;
    if (isNowCompleted) {
      final user = _ref.read(authControllerProvider).user;
      final openJourney = _ref.read(journeyWorkspaceProvider).openJourney;

      // If linked to the user's open journey, record a journey milestone update
      if (openJourney != null && openJourney.resource.courseId == course.id) {
        await _ref
            .read(journeyRepositoryProvider)
            .createJourneyUpdate(
              text:
                  'Completed ${week.weekLabel} (${week.progressBoardLabel}) — ${week.milestone}',
              now: now,
            );
        await _ref.read(journeyWorkspaceProvider.notifier).reconcileTimeline();
      }

      // Auto-post FinishX Group Milestone & Discussion Prompt
      if (user != null) {
        await _ref
            .read(groupControllerProvider.notifier)
            .publishMilestone(
              user: user,
              type: FeedActivityType.weeklyCommitmentCompleted,
              message:
                  '${user.firstName} completed ${week.weekLabel} (${week.progressBoardLabel}) of ${course.title}.',
              detailText:
                  'FinishX Group Discussion Prompt: ${week.discussionPrompt}',
              now: now,
            );

        final prog = updated[course.id];
        if (prog != null &&
            course.totalWeeks > 0 &&
            prog.completedWeeks.length >= course.totalWeeks) {
          await _ref
              .read(groupControllerProvider.notifier)
              .publishMilestone(
                user: user,
                type: FeedActivityType.journeyCompleted,
                message:
                    '${user.firstName} finished all ${course.totalWeeks} weekly milestones of "${course.title}"!',
                now: now,
              );
        }
      }
    }
    return isNowCompleted;
  }

  Future<void> sharePromptResponseWithGroup({
    required FinishXCourse course,
    required CourseWeekBreakdown week,
    required String responseText,
  }) async {
    final trimmed = responseText.trim();
    if (trimmed.isEmpty) return;
    final now = _now();

    final updated = await _repo.saveWeekReflectionAndMarkPromptShared(
      courseId: course.id,
      weekNumber: week.weekNumber,
      reflectionText: trimmed,
      markPromptShared: true,
      now: now,
    );
    state = state.copyWith(progressMap: updated);

    final user = _ref.read(authControllerProvider).user;
    if (user != null) {
      await _ref
          .read(groupControllerProvider.notifier)
          .publishMilestone(
            user: user,
            type: FeedActivityType.progressShared,
            message:
                '${user.firstName} reflected on ${course.title} · ${week.weekLabel} (${week.progressBoardLabel}):',
            detailText: '$trimmed\n— Prompt: "${week.discussionPrompt}"',
            now: now,
          );
    }
  }
}

final coursesControllerProvider =
    StateNotifierProvider<CoursesController, CoursesState>(
      (ref) => CoursesController(ref),
    );
