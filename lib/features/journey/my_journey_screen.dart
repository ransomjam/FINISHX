import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/courses_provider.dart';
import '../../application/providers/wizard_draft_provider.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/theme/finishx_typography.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_empty_state.dart';
import '../../core/widgets/finishx_progress.dart';
import '../../core/widgets/finishx_wave_card.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/journey.dart';
import '../../domain/services/progress_metrics_service.dart';
import '../courses/widgets/course_grid_card.dart';
import '../courses/widgets/course_picker_sheet.dart';
import '../courses/widgets/course_weekly_breakdown_section.dart';
import '../dashboard/widgets/assigned_tasks_card.dart';
import 'widgets/journey_dialogs.dart';

class MyJourneyScreen extends ConsumerStatefulWidget {
  const MyJourneyScreen({super.key});

  @override
  ConsumerState<MyJourneyScreen> createState() => _MyJourneyScreenState();
}

class _MyJourneyScreenState extends ConsumerState<MyJourneyScreen> {
  int _selectedTabIndex = 0; // 0: Overview, 1: Schedule, 2: Updates

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(groupControllerProvider.notifier).refreshMyAssignedTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final workspace = ref.watch(journeyWorkspaceProvider);
    final myAssignedTasks = ref.watch(groupControllerProvider).myAssignedTasks;
    final queueCount = ref.watch(archiveQueueControllerProvider).queue.length;
    final metrics = ref.watch(progressMetricsServiceProvider);
    final courseRepo = ref.watch(courseRepositoryProvider);
    final now = ref.watch(clockProvider)();
    final journey = workspace.openJourney;
    final linkedCourse = courseRepo.getCourseById(journey?.resource.courseId);
    final journeyProgress = journey != null
        ? metrics.evaluateJourneyProgress(
            journey: journey,
            sessions: workspace.sessions,
          )
        : null;
    final consistency = metrics.evaluateConsistency(
      sessions: workspace.sessions,
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF061C19),
      body: FinishXAmbientBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: FinishXSpacing.md,
              bottom: 112,
            ),
            child: ResponsiveContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Minimalist Header matching Screenshot 2
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Journey',
                        style: TextStyle(
                          fontFamily: FinishXTypography.headingFont,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      InkWell(
                        onTap: () => context.push('/queue'),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: FinishXColors.cardSurface,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: FinishXColors.kineticMint.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.layers_outlined,
                                size: 15,
                                color: FinishXColors.kineticMint,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Queue ($queueCount)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (journey == null)
                    FinishXEmptyState(
                      icon: Icons.route_outlined,
                      title: 'No active journey right now',
                      description:
                          'Start a focused journey or launch an item from your Queue.',
                      actionLabel: queueCount > 0
                          ? 'Open Journey Queue'
                          : 'Create Journey',
                      onAction: () {
                        if (queueCount > 0) {
                          context.push('/queue');
                        } else {
                          ref
                              .read(journeyWizardProvider.notifier)
                              .reset(isQueueMode: false);
                          context.push('/wizard');
                        }
                      },
                    )
                  else ...[
                    // Hero Wave Card matching Screenshot 2
                    _buildJourneyHeroWaveCard(
                      journey: journey,
                      progress: journeyProgress!,
                      consistencyPct: consistency.consistencyPercentage,
                    ),
                    const SizedBox(height: 14),

                    // Segmented Tab Bar: [Overview] [Schedule] [Updates]
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: FinishXColors.cardSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: FinishXColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          _JourneyTabPill(
                            label: 'Overview',
                            isSelected: _selectedTabIndex == 0,
                            onTap: () => setState(() => _selectedTabIndex = 0),
                          ),
                          _JourneyTabPill(
                            label: 'Schedule',
                            isSelected: _selectedTabIndex == 1,
                            onTap: () => setState(() => _selectedTabIndex = 1),
                          ),
                          _JourneyTabPill(
                            label: 'Updates',
                            isSelected: _selectedTabIndex == 2,
                            onTap: () => setState(() => _selectedTabIndex = 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_selectedTabIndex == 0) ...[
                      if (myAssignedTasks.isNotEmpty) ...[
                        AssignedTasksActivityCard(
                          tasks: myAssignedTasks,
                          onOpenGroup: () => context.go('/group'),
                          onToggleTask: (task) async {
                            await ref
                                .read(groupControllerProvider.notifier)
                                .toggleTaskStatus(
                                  groupId: task.groupId,
                                  taskId: task.id,
                                  completed: !task.isCompleted,
                                );
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (linkedCourse != null)
                        CourseWeeklyBreakdownSection(
                          course: linkedCourse,
                          compactPlanMode: true,
                        )
                      else
                        _buildAttachCourseCard(context),
                      const SizedBox(height: 16),
                      _buildActionsRow(context, journey),
                    ] else if (_selectedTabIndex == 1) ...[
                      _buildScheduleTab(
                        journey: journey,
                        textTheme: textTheme,
                      ),
                      const SizedBox(height: 16),
                      _buildActionsRow(context, journey),
                    ] else ...[
                      _buildUpdatesTab(
                        workspace: workspace,
                        now: now,
                        textTheme: textTheme,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJourneyHeroWaveCard({
    required Journey journey,
    required JourneyProgressSnapshot progress,
    required int consistencyPct,
  }) {
    final durationDays = DateTimeUtils.dateOnly(
      journey.targetCompletionDate,
    ).difference(DateTimeUtils.dateOnly(journey.startDate)).inDays.clamp(1, 9999);
    final daysPerWeek = journey.schedule.days.length;

    return FinishXWaveCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 2.5,
                height: 36,
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      journey.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: FinishXTypography.headingFont,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${journey.category.label} · ${journey.resource.type.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFA8C1B8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinishXProgressBar(
                  value: progress.measurableRatio,
                  height: 7,
                  trackColor: const Color(0xFF061C19).withValues(alpha: 0.8),
                  progressColor: FinishXColors.kineticMint,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${progress.percentage}%',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _JourneyMetricItem(
                  icon: Icons.calendar_today_outlined,
                  value: '$durationDays',
                  label: 'Days',
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _JourneyMetricItem(
                  icon: Icons.access_time_rounded,
                  value: '$daysPerWeek',
                  label: 'Days/Week',
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _JourneyMetricItem(
                  icon: Icons.layers_outlined,
                  value:
                      '${progress.completedSessions}/${progress.totalScheduledSessions}',
                  label: 'Sessions',
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _JourneyMetricItem(
                  icon: Icons.show_chart_rounded,
                  value: '$consistencyPct%',
                  label: 'Consistency',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttachCourseCard(BuildContext context) {
    return FinishXCard(
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.school_outlined,
                size: 19,
                color: FinishXColors.kineticMint,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Weekly Plan',
                  style: TextStyle(
                    fontFamily: FinishXTypography.headingFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/courses'),
                child: const Text(
                  'Explore →',
                  style: TextStyle(
                    fontSize: 12,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FinishXSecondaryButton(
            label: 'Attach a FinishX Course (Optional)',
            compact: true,
            icon: Icons.add_link_rounded,
            onPressed: () async {
              final picked = await CoursePickerBottomSheet.show(context);
              if (picked != null) {
                await ref
                    .read(coursesControllerProvider.notifier)
                    .linkCourseToActiveJourney(picked);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionsRow(BuildContext context, Journey journey) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _ActionSquareButton(
          icon: journey.status == JourneyStatus.paused
              ? Icons.play_arrow_rounded
              : Icons.pause_rounded,
          label: journey.status == JourneyStatus.paused ? 'Resume' : 'Pause',
          onTap: () async {
            final ctrl = ref.read(journeyWorkspaceProvider.notifier);
            if (journey.status == JourneyStatus.paused) {
              await ctrl.resumeJourney();
            } else {
              final reason = await JourneyDialogs.showPauseDialog(context);
              if (reason != null) {
                await ctrl.pauseJourney(reason);
              }
            }
          },
        ),
        _ActionSquareButton(
          icon: Icons.update_rounded,
          label: 'Extend',
          onTap: () async {
            final revised = await JourneyDialogs.showExtendDialog(
              context: context,
              journey: journey,
            );
            if (revised != null) {
              await ref
                  .read(journeyWorkspaceProvider.notifier)
                  .extendJourney(revised);
            }
          },
        ),
        _ActionSquareButton(
          icon: Icons.edit_calendar_outlined,
          label: 'Edit',
          onTap: () async {
            final revised = await JourneyDialogs.showEditScheduleSheet(
              context: context,
              initialDays: journey.schedule.sortedDays,
            );
            if (revised != null) {
              await ref
                  .read(journeyWorkspaceProvider.notifier)
                  .updateCommitmentSchedule(revised);
            }
          },
        ),
        _ActionSquareButton(
          icon: Icons.close_rounded,
          label: 'Cancel',
          isDestructive: true,
          onTap: () async {
            final (confirmed, reason) = await JourneyDialogs.showCancelDialog(
              context,
            );
            if (confirmed) {
              await ref
                  .read(journeyWorkspaceProvider.notifier)
                  .cancelJourney(reason: reason);
              if (context.mounted) {
                context.go('/archive');
              }
            }
          },
        ),
      ],
    );
  }

  Widget _buildScheduleTab({
    required Journey journey,
    required TextTheme textTheme,
  }) {
    return FinishXCard(
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Schedule',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: FinishXColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/schedule'),
                child: const Text('Calendar'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...journey.schedule.sortedDays.map(
            (d) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateTimeUtils.weekdayFullName(d.weekday),
                    style: textTheme.bodyMedium?.copyWith(
                      color: FinishXColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    DateTimeUtils.formatTimeRange(
                      d.startHour,
                      d.startMinute,
                      d.endHour,
                      d.endMinute,
                    ),
                    style: textTheme.bodySmall?.copyWith(
                      color: FinishXColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdatesTab({
    required ActiveJourneyWorkspaceState workspace,
    required DateTime now,
    required TextTheme textTheme,
  }) {
    return FinishXCard(
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Updates (${workspace.updates.length})',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: FinishXColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: FinishXColors.kineticMint,
                ),
                onPressed: () => context.push('/journey-update'),
              ),
            ],
          ),
          if (workspace.updates.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No updates logged yet.',
                style: textTheme.bodySmall?.copyWith(
                  color: FinishXColors.textSecondary,
                ),
              ),
            )
          else
            ...workspace.updates.map(
              (u) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: FinishXColors.cardSurfaceLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.text,
                        style: textTheme.bodyMedium?.copyWith(
                          color: FinishXColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateTimeUtils.formatRelativeDateTime(u.createdAt, now),
                        style: textTheme.labelSmall?.copyWith(
                          color: FinishXColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _JourneyMetricItem extends StatelessWidget {
  const _JourneyMetricItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 15, color: FinishXColors.kineticMint),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: FinishXTypography.headingFont,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFFA8C1B8),
          ),
        ),
      ],
    );
  }
}

class _JourneyTabPill extends StatelessWidget {
  const _JourneyTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? FinishXColors.kineticMint : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected
                  ? FinishXColors.darkBg
                  : FinishXColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionSquareButton extends StatelessWidget {
  const _ActionSquareButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: FinishXColors.cardSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDestructive
                    ? FinishXColors.mutedBrick.withValues(alpha: 0.4)
                    : FinishXColors.cardBorder,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDestructive
                  ? FinishXColors.mutedBrick
                  : FinishXColors.kineticMint,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDestructive
                  ? FinishXColors.mutedBrick
                  : FinishXColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
