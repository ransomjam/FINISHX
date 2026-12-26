import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/providers/courses_provider.dart';
import '../../../application/providers/wizard_draft_provider.dart';
import '../../../core/theme/finishx_colors.dart';
import '../../../core/theme/finishx_spacing.dart';
import '../../../core/theme/finishx_typography.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/course_thumbnail_image.dart';
import '../../../core/widgets/finishx_card.dart';
import '../../../data/datasources/course_catalogue_data.dart';
import '../../courses/widgets/course_picker_sheet.dart';

/// Step 1 — Name Anything (Custom / Other) OR Optionally Pick a FinishX Course
class WizardStepNameAndCourse extends ConsumerStatefulWidget {
  const WizardStepNameAndCourse({super.key});

  @override
  ConsumerState<WizardStepNameAndCourse> createState() =>
      _WizardStepNameAndCourseState();
}

class _WizardStepNameAndCourseState
    extends ConsumerState<WizardStepNameAndCourse> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(journeyWizardProvider).journeyName,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String>(journeyWizardProvider.select((s) => s.journeyName), (
      prev,
      next,
    ) {
      if (_controller.text != next) {
        _controller.text = next;
        _controller.selection = TextSelection.collapsed(offset: next.length);
      }
    });

    final draft = ref.watch(journeyWizardProvider);
    final notifier = ref.read(journeyWizardProvider.notifier);
    final courseRepo = ref.watch(courseRepositoryProvider);
    final selectedCourse = courseRepo.getCourseById(draft.selectedCourseId);
    final textTheme = Theme.of(context).textTheme;

    final featuredCourses = kFinishXCourseCatalogue
        .where((c) => c.isFeatured)
        .take(10)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What do you want to finish?',
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: FinishXColors.textPrimary,
          ),
        ),
        const SizedBox(height: FinishXSpacing.md),

        // Free-text input: any study, alarm, meeting, habit, or goal — zero limits
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (val) {
            if (draft.selectedCourseId != null &&
                selectedCourse != null &&
                val.trim() != selectedCourse.title) {
              notifier.clearSelectedCourse();
            }
            notifier.setJourneyName(val);
          },
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            hintText: 'Study, alarm, meeting, workout, or anything...',
            hintStyle: const TextStyle(color: FinishXColors.textMuted),
            prefixIcon: const Icon(
              Icons.edit_outlined,
              color: FinishXColors.kineticMint,
              size: 20,
            ),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: FinishXColors.textSecondary,
                    ),
                    onPressed: () {
                      _controller.clear();
                      notifier.clearSelectedCourse();
                      notifier.setJourneyName('');
                    },
                  )
                : null,
            filled: true,
            fillColor: FinishXColors.cardSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(FinishXSpacing.radiusMd),
              borderSide: const BorderSide(color: FinishXColors.cardBorder),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Explicit "Other / Custom" action pill
        Row(
          children: [
            ActionChip(
              avatar: const Icon(
                Icons.add_circle_outline_rounded,
                size: 16,
                color: FinishXColors.kineticMint,
              ),
              label: const Text(
                'Other / Custom',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: FinishXColors.cardSurface,
              side: BorderSide(
                color: selectedCourse == null
                    ? FinishXColors.kineticMint.withValues(alpha: 0.6)
                    : FinishXColors.cardBorder,
              ),
              onPressed: () {
                if (selectedCourse != null) {
                  notifier.clearSelectedCourse();
                  _controller.clear();
                  notifier.setJourneyName('');
                }
                _focusNode.requestFocus();
              },
            ),
            if (selectedCourse != null) ...[
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  selectedCourse.id,
                  style: const TextStyle(
                    color: FinishXColors.darkBg,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor: FinishXColors.kineticMint,
                deleteIconColor: FinishXColors.darkBg,
                onDeleted: () {
                  notifier.clearSelectedCourse();
                },
              ),
            ],
          ],
        ),

        const SizedBox(height: FinishXSpacing.xl),

        // Optional FinishX Courses list right inside onboarding
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Or pick a course (optional)',
              style: TextStyle(
                fontFamily: FinishXTypography.headingFont,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: () async {
                final picked = await CoursePickerBottomSheet.show(
                  context,
                  selectedCourseId: draft.selectedCourseId,
                );
                if (picked != null) {
                  notifier.applyCourse(picked);
                }
              },
              child: const Text(
                'All 150 →',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: FinishXColors.kineticMint,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...featuredCourses.map((course) {
          final isSelected = draft.selectedCourseId == course.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FinishXCard(
              padding: const EdgeInsets.all(10),
              variant: isSelected
                  ? FinishXCardVariant.mintTint
                  : FinishXCardVariant.surface,
              onTap: () {
                if (isSelected) {
                  notifier.clearSelectedCourse();
                } else {
                  notifier.applyCourse(course);
                }
              },
              child: Row(
                children: [
                  CourseThumbnailImage(
                    course: course,
                    width: 78,
                    height: 54,
                    borderRadius: 9,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: FinishXTypography.headingFont,
                            fontSize: 13.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${course.shortProvider} · ${course.shortDuration}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFA8C1B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? FinishXColors.kineticMint
                        : FinishXColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Step 2 — Combined Days & Schedule (Starts TODAY by default; optional Start Later)
class WizardStepScheduleAndCommit extends ConsumerWidget {
  const WizardStepScheduleAndCommit({super.key});

  Future<void> _pickTime({
    required BuildContext context,
    required int initialHour,
    required int initialMinute,
    required void Function(int hour, int minute) onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
    );
    if (picked != null) {
      onSelected(picked.hour, picked.minute);
    }
  }

  Future<void> _pickLaterDate({
    required BuildContext context,
    required DateTime today,
    required DateTime currentStart,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final firstDate = today.add(const Duration(days: 1));
    final initial = currentStart.isAfter(today) ? currentStart : firstDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: today.add(const Duration(days: 180)),
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(journeyWizardProvider);
    final notifier = ref.read(journeyWizardProvider.notifier);
    final days = draft.orderedCommitmentDays;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTimeUtils.dateOnly(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pick your schedule',
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: FinishXColors.textPrimary,
          ),
        ),
        const SizedBox(height: FinishXSpacing.md),

        // Start Today (default) vs Start Later (optional)
        if (!draft.isQueueMode) ...[
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => notifier.setStartsToday(true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: draft.startsToday
                          ? FinishXColors.kineticMint.withValues(alpha: 0.18)
                          : FinishXColors.cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: draft.startsToday
                            ? FinishXColors.kineticMint
                            : FinishXColors.cardBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: draft.startsToday
                              ? FinishXColors.kineticMint
                              : FinishXColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Start Today',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: draft.startsToday
                                ? FinishXColors.kineticMint
                                : FinishXColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    notifier.setStartsToday(false);
                    await _pickLaterDate(
                      context: context,
                      today: today,
                      currentStart: draft.startDate,
                      onPicked: notifier.setStartDate,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: !draft.startsToday
                          ? FinishXColors.kineticMint.withValues(alpha: 0.18)
                          : FinishXColors.cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: !draft.startsToday
                            ? FinishXColors.kineticMint
                            : FinishXColors.cardBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: !draft.startsToday
                              ? FinishXColors.kineticMint
                              : FinishXColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            !draft.startsToday
                                ? DateTimeUtils.formatShortDate(draft.startDate)
                                : 'Start Later',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: !draft.startsToday
                                  ? FinishXColors.kineticMint
                                  : FinishXColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: FinishXSpacing.md),
        ],

        // Compact Mon–Sun selector pills
        Row(
          children: List.generate(7, (index) {
            final weekday = index + 1;
            final selected = draft.selectedWeekdays.contains(weekday);
            final short = DateTimeUtils.weekdayShortName(weekday);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 6 ? 6 : 0),
                child: GestureDetector(
                  onTap: () => notifier.toggleWeekday(weekday),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? FinishXColors.kineticMint
                          : FinishXColors.cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? FinishXColors.kineticMint
                            : FinishXColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      short.substring(0, 1),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? FinishXColors.darkBg
                            : FinishXColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: FinishXSpacing.lg),

        // Time slots for selected days
        ...days.map((day) {
          final dayNameShort = DateTimeUtils.weekdayShortName(day.weekday);
          final isTodaySlot = draft.startsToday && day.weekday == now.weekday;
          final timeRangeStr = DateTimeUtils.formatTimeRange(
            day.startHour,
            day.startMinute,
            day.endHour,
            day.endMinute,
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FinishXCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => _pickTime(
                context: context,
                initialHour: day.startHour,
                initialMinute: day.startMinute,
                onSelected: (h, m) => notifier.updateDayTime(
                  weekday: day.weekday,
                  startHour: h,
                  startMinute: m,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isTodaySlot
                          ? FinishXColors.kineticMint
                          : FinishXColors.kineticMint.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isTodaySlot ? 'Today' : dayNameShort,
                      style: TextStyle(
                        color: isTodaySlot
                            ? FinishXColors.darkBg
                            : FinishXColors.kineticMint,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: FinishXColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      timeRangeStr,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: FinishXColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: FinishXColors.textSecondary,
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: FinishXSpacing.md),

        // Compact commitment card (no junk prose)
        FinishXCard(
          variant: FinishXCardVariant.mintTint,
          padding: const EdgeInsets.all(FinishXSpacing.md),
          child: Row(
            children: [
              const Icon(
                Icons.flag_rounded,
                color: FinishXColors.kineticMint,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      draft.journeyName.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: FinishXTypography.headingFont,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${days.length}x / week · ${draft.category.label}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA8C1B8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
