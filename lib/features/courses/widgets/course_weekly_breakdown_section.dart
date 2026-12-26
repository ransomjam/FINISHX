import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/providers/courses_provider.dart';
import '../../../core/theme/finishx_colors.dart';
import '../../../core/theme/finishx_typography.dart';
import '../../../domain/models/finishx_course.dart';

/// Reusable interactive Weekly Breakdown & Progress Board widget with
/// checkable milestones and FinishX auto-generated Group Discussion Prompts.
class CourseWeeklyBreakdownSection extends ConsumerWidget {
  const CourseWeeklyBreakdownSection({
    super.key,
    required this.course,
    this.showHeader = true,
    this.compactPlanMode = false,
  });

  final FinishXCourse course;
  final bool showHeader;
  final bool compactPlanMode;

  Future<void> _showPromptShareSheet(
    BuildContext context,
    WidgetRef ref,
    CourseWeekBreakdown week,
    String? initialText,
  ) async {
    final controller = TextEditingController(text: initialText ?? '');
    final submitted = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D2622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${week.weekLabel} · ${week.progressBoardLabel}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: FinishXColors.kineticMint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'FinishX Group Prompt',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFFA8C1B8)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                week.discussionPrompt,
                style: const TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 3,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText:
                      'Share your brief takeaway for your accountability group...',
                  hintStyle: const TextStyle(color: Color(0xFF75968D)),
                  filled: true,
                  fillColor: const Color(0xFF153B35).withValues(alpha: 0.7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: FinishXColors.kineticMint.withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FinishXColors.kineticMint,
                    foregroundColor: const Color(0xFF061C19),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.groups_2_rounded, size: 19),
                  label: const Text(
                    'Share Reflection with Group',
                    style: TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop(controller.text.trim());
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (submitted != null && submitted.isNotEmpty) {
      await ref
          .read(coursesControllerProvider.notifier)
          .sharePromptResponseWithGroup(
            course: course,
            week: week,
            responseText: submitted,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Shared your weekly reflection with your Accountability Group.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesState = ref.watch(coursesControllerProvider);
    final notifier = ref.read(coursesControllerProvider.notifier);
    final progress = coursesState.progressFor(course.id);
    final completedCount = progress?.completedWeeks.length ?? 0;
    final totalWeeks = course.totalWeeks;
    final pct = progress?.progressPercentageForTotal(totalWeeks) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                compactPlanMode
                    ? 'Weekly Plan'
                    : 'Weekly Breakdown & Milestones',
                style: const TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$completedCount/$totalWeeks Weeks · $pct%',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
            ],
          ),
          if (!compactPlanMode) ...[
            const SizedBox(height: 6),
            const Text(
              'Check off each week as you complete it. FinishX automatically generates group discussion prompts for your cohort.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFFA8C1B8),
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
        ],

        if (compactPlanMode)
          for (var i = 0; i < course.weeklyBreakdowns.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CompactWeekPlanRow(
                week: course.weeklyBreakdowns[i],
                isCompleted:
                    progress?.isWeekCompleted(
                      course.weeklyBreakdowns[i].weekNumber,
                    ) ??
                    false,
                isCurrentHighlight: i == completedCount,
                onToggleComplete: () async {
                  final week = course.weeklyBreakdowns[i];
                  final completed = await notifier.toggleWeekCompleted(
                    course: course,
                    week: week,
                  );
                  if (completed && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${week.weekLabel} (${week.progressBoardLabel}) completed!',
                        ),
                      ),
                    );
                  }
                },
                onOpenDetails: () => _showPromptShareSheet(
                  context,
                  ref,
                  course.weeklyBreakdowns[i],
                  progress?.weekReflections[
                    course.weeklyBreakdowns[i].weekNumber
                  ],
                ),
              ),
            )
        else
          for (final week in course.weeklyBreakdowns)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _WeekBreakdownCard(
                week: week,
                isCompleted: progress?.isWeekCompleted(week.weekNumber) ?? false,
                savedReflection: progress?.weekReflections[week.weekNumber],
                onToggleComplete: () async {
                  final completed = await notifier.toggleWeekCompleted(
                    course: course,
                    week: week,
                  );
                  if (completed && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${week.weekLabel} (${week.progressBoardLabel}) marked complete! Auto-shared prompt to your group.',
                        ),
                      ),
                    );
                  }
                },
                onSharePrompt: () => _showPromptShareSheet(
                  context,
                  ref,
                  week,
                  progress?.weekReflections[week.weekNumber],
                ),
              ),
            ),
      ],
    );
  }
}

class _CompactWeekPlanRow extends StatelessWidget {
  const _CompactWeekPlanRow({
    required this.week,
    required this.isCompleted,
    required this.isCurrentHighlight,
    required this.onToggleComplete,
    required this.onOpenDetails,
  });

  final CourseWeekBreakdown week;
  final bool isCompleted;
  final bool isCurrentHighlight;
  final VoidCallback onToggleComplete;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final pct = isCompleted ? 100 : 0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenDetails,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0A211D),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: (isCurrentHighlight || isCompleted)
                  ? FinishXColors.kineticMint.withValues(alpha: 0.72)
                  : FinishXColors.kineticMint.withValues(alpha: 0.18),
              width: (isCurrentHighlight || isCompleted) ? 1.3 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      week.weekLabel,
                      style: const TextStyle(
                        fontFamily: FinishXTypography.headingFont,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      week.progressBoardLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA8C1B8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: isCompleted ? 1.0 : 0.0,
                        minHeight: 4,
                        backgroundColor: const Color(0xFF153B35),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          FinishXColors.kineticMint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '$pct%',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: FinishXColors.kineticMint,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onToggleComplete,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? FinishXColors.kineticMint
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isCompleted
                          ? FinishXColors.kineticMint
                          : const Color(0xFF8FA8A0),
                      width: 1.5,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Color(0xFF061C19),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: Colors.white70,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekBreakdownCard extends StatelessWidget {
  const _WeekBreakdownCard({
    required this.week,
    required this.isCompleted,
    required this.onToggleComplete,
    required this.onSharePrompt,
    this.savedReflection,
  });

  final CourseWeekBreakdown week;
  final bool isCompleted;
  final VoidCallback onToggleComplete;
  final VoidCallback onSharePrompt;
  final String? savedReflection;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF183B36).withValues(alpha: 0.65),
            const Color(0xFF0C2420).withValues(alpha: 0.80),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCompleted
              ? FinishXColors.kineticMint.withValues(alpha: 0.50)
              : FinishXColors.kineticMint.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkable 26px milestone circle matching DESIGN.md
              GestureDetector(
                onTap: onToggleComplete,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? FinishXColors.kineticMint
                        : const Color(0xFF0A231F),
                    border: isCompleted
                        ? null
                        : Border.all(
                            color: const Color(0xFF285B50),
                            width: 1.6,
                          ),
                  ),
                  child: isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: Color(0xFF041613),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          week.weekLabel.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: isCompleted
                                ? FinishXColors.kineticMint
                                : const Color(0xFFA8C1B8),
                          ),
                        ),
                        if (week.progressBoardLabel.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: FinishXColors.kineticMint.withValues(
                                alpha: 0.15,
                              ),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              week.progressBoardLabel,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: FinishXColors.kineticMint,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      week.milestone,
                      style: TextStyle(
                        fontFamily: FinishXTypography.headingFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: isCompleted
                            ? Colors.white.withValues(alpha: 0.92)
                            : Colors.white,
                      ),
                    ),
                    if (week.topicsCovered.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        'Topics: ${week.topicsCovered}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFA8C1B8),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Auto FinishX Group Discussion Prompt box
          if (week.discussionPrompt.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFF0A231F).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 14,
                        color: FinishXColors.kineticMint,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'AUTO GROUP DISCUSSION PROMPT · FINISHX',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: FinishXColors.kineticMint,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: onSharePrompt,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            savedReflection != null
                                ? 'Edit Note →'
                                : 'Share with Group →',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: FinishXColors.kineticMint,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '“${week.discussionPrompt}”',
                    style: const TextStyle(
                      fontSize: 12.2,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      height: 1.35,
                    ),
                  ),
                  if (savedReflection != null &&
                      savedReflection!.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: FinishXColors.kineticMint.withValues(
                          alpha: 0.10,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Your reflection: $savedReflection',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFCFE8E2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
