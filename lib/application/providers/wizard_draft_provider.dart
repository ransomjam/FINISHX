import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_time_utils.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/commitment_day.dart';
import '../../domain/models/finishx_course.dart';
import '../../domain/models/learning_resource.dart';
import '../../domain/services/commitment_calculator.dart';
import '../../domain/services/journey_auto_planner.dart';
import 'app_providers.dart';

class JourneyWizardDraft {
  const JourneyWizardDraft({
    required this.stepIndex,
    required this.isQueueMode,
    required this.journeyName,
    required this.category,
    required this.resourceType,
    required this.resourceName,
    required this.resourceUrl,
    this.selectedCourseId,
    required this.startsToday,
    required this.startDate,
    required this.targetCompletionDate,
    required this.selectedWeekdays,
    required this.daySchedules,
  });

  /// Fast 2-step flow:
  /// 0 = What do you want to finish? (Free-text custom name OR optional FinishX course)
  /// 1 = Schedule & Commit (Starts TODAY by default unless user picks Start Later)
  static const int totalSteps = 2;

  final int stepIndex;
  final bool isQueueMode;
  final String journeyName;
  final JourneyCategory category;
  final ResourceType resourceType;
  final String resourceName;
  final String resourceUrl;
  final String? selectedCourseId;
  final bool startsToday;
  final DateTime startDate;
  final DateTime targetCompletionDate;
  final Set<int> selectedWeekdays;
  final Map<int, CommitmentDay> daySchedules;

  /// Computes a smart upcoming slot on TODAY so a user can always start today
  /// rather than being pushed into next week.
  static CommitmentDay smartTodaySlot(DateTime now) {
    final todayWeekday = now.weekday;
    if (now.hour < 22) {
      final startHour = now.hour + 1;
      final endHour = (startHour + 1).clamp(startHour, 23);
      return CommitmentDay(
        weekday: todayWeekday,
        startHour: startHour,
        startMinute: 0,
        endHour: endHour,
        endMinute: 0,
      );
    }
    if (now.hour == 22) {
      return CommitmentDay(
        weekday: todayWeekday,
        startHour: 22,
        startMinute: 45,
        endHour: 23,
        endMinute: 45,
      );
    }
    final startMin = (now.minute + 5).clamp(0, 50);
    return CommitmentDay(
      weekday: todayWeekday,
      startHour: 23,
      startMinute: startMin,
      endHour: 23,
      endMinute: 59,
    );
  }

  factory JourneyWizardDraft.initial(DateTime now, {bool isQueueMode = false}) {
    final today = DateTimeUtils.dateOnly(now);
    final defaultStart = isQueueMode
        ? today.add(const Duration(days: 7))
        : today;
    final defaultTarget = defaultStart.add(const Duration(days: 60));

    // Always include TODAY (plus +2 and +4 days) so users start today, never next week
    final w1 = now.weekday;
    final w2 = ((w1 - 1 + 2) % 7) + 1;
    final w3 = ((w1 - 1 + 4) % 7) + 1;
    final defaultWeekdays = {w1, w2, w3};

    final todaySlot = smartTodaySlot(now);

    return JourneyWizardDraft(
      stepIndex: 0,
      isQueueMode: isQueueMode,
      journeyName: '',
      category: JourneyCategory.other,
      resourceType: ResourceType.other,
      resourceName: '',
      resourceUrl: '',
      startsToday: !isQueueMode,
      startDate: defaultStart,
      targetCompletionDate: defaultTarget,
      selectedWeekdays: defaultWeekdays,
      daySchedules: {
        for (final w in defaultWeekdays)
          w: w == w1 && !isQueueMode
              ? todaySlot
              : CommitmentDay(
                  weekday: w,
                  startHour: todaySlot.startHour.clamp(8, 21),
                  startMinute: 0,
                  endHour: (todaySlot.startHour.clamp(8, 21) + 1).clamp(9, 22),
                  endMinute: 0,
                ),
      },
    );
  }

  List<CommitmentDay> get orderedCommitmentDays {
    final days = selectedWeekdays.toList()..sort();
    return days.map((w) {
      return daySchedules[w] ??
          CommitmentDay(
            weekday: w,
            startHour: 19,
            startMinute: 0,
            endHour: 20,
            endMinute: 0,
          );
    }).toList();
  }

  LearningResource get learningResource => LearningResource(
    type: resourceType,
    name: resourceName.trim().isEmpty ? null : resourceName.trim(),
    url: resourceUrl.trim().isEmpty ? null : resourceUrl.trim(),
    courseId: selectedCourseId,
  );

  bool get isValidTimeline => DateTimeUtils.dateOnly(
    targetCompletionDate,
  ).isAfter(DateTimeUtils.dateOnly(startDate));

  bool get areAllDayTimesValid =>
      orderedCommitmentDays.isNotEmpty &&
      orderedCommitmentDays.every((d) => d.isValidSameDayRange);

  bool canContinueFromStep(int step) {
    return switch (step) {
      0 => journeyName.trim().length >= 2,
      1 => journeyName.trim().length >= 2 && areAllDayTimesValid,
      _ => false,
    };
  }

  JourneyWizardDraft copyWith({
    int? stepIndex,
    bool? isQueueMode,
    String? journeyName,
    JourneyCategory? category,
    ResourceType? resourceType,
    String? resourceName,
    String? resourceUrl,
    String? selectedCourseId,
    bool clearSelectedCourse = false,
    bool? startsToday,
    DateTime? startDate,
    DateTime? targetCompletionDate,
    Set<int>? selectedWeekdays,
    Map<int, CommitmentDay>? daySchedules,
  }) {
    return JourneyWizardDraft(
      stepIndex: stepIndex ?? this.stepIndex,
      isQueueMode: isQueueMode ?? this.isQueueMode,
      journeyName: journeyName ?? this.journeyName,
      category: category ?? this.category,
      resourceType: resourceType ?? this.resourceType,
      resourceName: resourceName ?? this.resourceName,
      resourceUrl: resourceUrl ?? this.resourceUrl,
      selectedCourseId: clearSelectedCourse
          ? null
          : (selectedCourseId ?? this.selectedCourseId),
      startsToday: startsToday ?? this.startsToday,
      startDate: startDate ?? this.startDate,
      targetCompletionDate: targetCompletionDate ?? this.targetCompletionDate,
      selectedWeekdays: selectedWeekdays ?? this.selectedWeekdays,
      daySchedules: daySchedules ?? this.daySchedules,
    );
  }
}

class JourneyWizardController extends StateNotifier<JourneyWizardDraft> {
  JourneyWizardController(this._clock)
    : super(JourneyWizardDraft.initial(_clock()));

  final DateTime Function() _clock;

  void reset({bool isQueueMode = false, FinishXCourse? preselectedCourse}) {
    state = JourneyWizardDraft.initial(_clock(), isQueueMode: isQueueMode);
    if (preselectedCourse != null) {
      applyCourse(preselectedCourse);
    }
  }

  void applyCourse(FinishXCourse course) {
    final daysHorizon = JourneyAutoPlanner.inferDurationDays(
      course.title,
      course: course,
    );
    final newTarget = state.startDate.add(Duration(days: daysHorizon));
    state = state.copyWith(
      journeyName: course.title,
      category: course.journeyCategory,
      resourceType: course.resourceType,
      resourceName: '${course.shortProvider} · ${course.title}',
      resourceUrl: course.courseUrl,
      selectedCourseId: course.id,
      targetCompletionDate: newTarget,
    );
  }

  void clearSelectedCourse() {
    final inferredCategory = JourneyAutoPlanner.inferCategory(
      state.journeyName,
    );
    final inferredDays = JourneyAutoPlanner.inferDurationDays(
      state.journeyName,
    );
    state = state.copyWith(
      clearSelectedCourse: true,
      category: inferredCategory,
      resourceType: ResourceType.other,
      resourceName: '',
      resourceUrl: '',
      targetCompletionDate: state.startDate.add(Duration(days: inferredDays)),
    );
  }

  void setStep(int step) {
    state = state.copyWith(
      stepIndex: step.clamp(0, JourneyWizardDraft.totalSteps - 1),
    );
  }

  void nextStep() {
    if (state.canContinueFromStep(state.stepIndex) &&
        state.stepIndex < JourneyWizardDraft.totalSteps - 1) {
      state = state.copyWith(stepIndex: state.stepIndex + 1);
    }
  }

  void previousStep() {
    if (state.stepIndex > 0) {
      state = state.copyWith(stepIndex: state.stepIndex - 1);
    }
  }

  /// Sets custom journey name and automatically assigns category + timeline.
  void setJourneyName(String value) {
    final inferredCategory = state.selectedCourseId != null
        ? state.category
        : JourneyAutoPlanner.inferCategory(value);
    final inferredDays = state.selectedCourseId != null
        ? state.targetCompletionDate.difference(state.startDate).inDays
        : JourneyAutoPlanner.inferDurationDays(value);
    state = state.copyWith(
      journeyName: value,
      category: inferredCategory,
      targetCompletionDate: state.startDate.add(Duration(days: inferredDays)),
    );
  }

  /// Defaults to Start Today; user can optionally opt into a later start date.
  void setStartsToday(bool startsToday) {
    final now = _clock();
    final today = DateTimeUtils.dateOnly(now);
    final durationDays = state.targetCompletionDate
        .difference(state.startDate)
        .inDays
        .clamp(14, 365);

    if (startsToday) {
      final nextDays = Set<int>.from(state.selectedWeekdays)..add(now.weekday);
      final nextMap = Map<int, CommitmentDay>.from(state.daySchedules);
      // Preserve any custom time the user already picked for today
      nextMap.putIfAbsent(
        now.weekday,
        () => JourneyWizardDraft.smartTodaySlot(now),
      );
      state = state.copyWith(
        startsToday: true,
        startDate: today,
        targetCompletionDate: today.add(Duration(days: durationDays)),
        selectedWeekdays: nextDays,
        daySchedules: nextMap,
      );
    } else {
      final futureStart = state.startDate.isAfter(today)
          ? state.startDate
          : today.add(const Duration(days: 1));
      state = state.copyWith(
        startsToday: false,
        startDate: futureStart,
        targetCompletionDate: futureStart.add(Duration(days: durationDays)),
      );
    }
  }

  void setStartDate(DateTime date) {
    final now = _clock();
    final clean = DateTimeUtils.dateOnly(date);
    final today = DateTimeUtils.dateOnly(now);
    final durationDays = state.targetCompletionDate
        .difference(state.startDate)
        .inDays
        .clamp(14, 365);
    final isToday = !clean.isAfter(today);

    final nextDays = Set<int>.from(state.selectedWeekdays)..add(clean.weekday);
    final nextMap = Map<int, CommitmentDay>.from(state.daySchedules);
    nextMap.putIfAbsent(
      clean.weekday,
      () => isToday
          ? JourneyWizardDraft.smartTodaySlot(now)
          : CommitmentDay(
              weekday: clean.weekday,
              startHour: 19,
              startMinute: 0,
              endHour: 20,
              endMinute: 0,
            ),
    );

    state = state.copyWith(
      startsToday: isToday,
      startDate: isToday ? today : clean,
      targetCompletionDate: (isToday ? today : clean).add(
        Duration(days: durationDays),
      ),
      selectedWeekdays: nextDays,
      daySchedules: nextMap,
    );
  }

  void setCategory(JourneyCategory category) {
    state = state.copyWith(category: category);
  }

  void setResourceType(ResourceType type) {
    state = state.copyWith(resourceType: type);
  }

  void setResourceName(String value) {
    state = state.copyWith(resourceName: value);
  }

  void setResourceUrl(String value) {
    state = state.copyWith(resourceUrl: value);
  }

  void toggleWeekday(int weekday) {
    final now = _clock();
    final nextSet = Set<int>.from(state.selectedWeekdays);
    final nextMap = Map<int, CommitmentDay>.from(state.daySchedules);
    if (nextSet.contains(weekday)) {
      if (nextSet.length > 1) {
        nextSet.remove(weekday);
      }
    } else {
      nextSet.add(weekday);
      final reference = state.daySchedules.values.isNotEmpty
          ? state.daySchedules.values.first
          : null;
      nextMap.putIfAbsent(
        weekday,
        () => reference != null
            ? CommitmentDay(
                weekday: weekday,
                startHour: reference.startHour,
                startMinute: reference.startMinute,
                endHour: reference.endHour,
                endMinute: reference.endMinute,
              )
            : (weekday == now.weekday && state.startsToday
                  ? JourneyWizardDraft.smartTodaySlot(now)
                  : CommitmentDay(
                      weekday: weekday,
                      startHour: 19,
                      startMinute: 0,
                      endHour: 20,
                      endMinute: 0,
                    )),
      );
    }
    state = state.copyWith(selectedWeekdays: nextSet, daySchedules: nextMap);
  }

  void updateDayTime({
    required int weekday,
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
  }) {
    final nextMap = Map<int, CommitmentDay>.from(state.daySchedules);
    final current =
        nextMap[weekday] ??
        CommitmentDay(
          weekday: weekday,
          startHour: 19,
          startMinute: 0,
          endHour: 20,
          endMinute: 0,
        );
    final prevDuration = current.durationMinutes.clamp(30, 180);
    final updatedStartHour = startHour ?? current.startHour;
    final updatedStartMinute = startMinute ?? current.startMinute;
    var updatedEndHour = endHour ?? current.endHour;
    var updatedEndMinute = endMinute ?? current.endMinute;

    // When the user picks a new start time, keep their exact chosen start time
    // and shift the end time cleanly by the session duration (default 60 min).
    if (startHour != null && endHour == null) {
      final startTotal = updatedStartHour * 60 + updatedStartMinute;
      final nextEnd = (startTotal + prevDuration).clamp(
        startTotal + 15,
        23 * 60 + 59,
      );
      updatedEndHour = nextEnd ~/ 60;
      updatedEndMinute = nextEnd % 60;
    }

    nextMap[weekday] = current.copyWith(
      startHour: updatedStartHour,
      startMinute: updatedStartMinute,
      endHour: updatedEndHour,
      endMinute: updatedEndMinute,
    );
    state = state.copyWith(daySchedules: nextMap);
  }

  ScheduleSummaryMetrics computeSummaryMetrics() {
    return const CommitmentCalculator().calculateScheduleMetrics(
      state.orderedCommitmentDays,
    );
  }
}

final journeyWizardProvider =
    StateNotifierProvider<JourneyWizardController, JourneyWizardDraft>(
      (ref) => JourneyWizardController(ref.watch(clockProvider)),
    );
