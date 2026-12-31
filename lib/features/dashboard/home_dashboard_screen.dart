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
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_empty_state.dart';
import '../../core/widgets/finishx_user_avatar.dart';
import '../../domain/enums/app_enums.dart';
import '../courses/widgets/course_grid_card.dart';
import 'widgets/assigned_tasks_card.dart';
import 'widgets/dashboard_cards.dart';

class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(groupControllerProvider.notifier).refreshMyAssignedTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final workspace = ref.watch(journeyWorkspaceProvider);
    final archiveQueue = ref.watch(archiveQueueControllerProvider);
    final notifications = ref.watch(notificationsControllerProvider);
    final coursesState = ref.watch(coursesControllerProvider);
    final courseRepo = ref.watch(courseRepositoryProvider);
    final myAssignedTasks = ref.watch(groupControllerProvider).myAssignedTasks;

    final rules = ref.watch(journeyRulesServiceProvider);
    final metrics = ref.watch(progressMetricsServiceProvider);
    final now = ref.watch(clockProvider)();

    final user = auth.user;
    final journey = workspace.openJourney;
    final unreadCount = notifications.where((n) => !n.isRead).length;
    final textTheme = Theme.of(context).textTheme;

    final nextSession = journey != null
        ? rules.findNextCommitmentSession(workspace.sessions, now)
        : null;
    final unresolvedMissed = journey != null
        ? rules.findUnresolvedMissedSession(workspace.sessions)
        : null;
    final showMissedBanner =
        unresolvedMissed != null &&
        unresolvedMissed.id != workspace.dismissedMissedSessionId;

    final sundayCheckInPending =
        journey != null &&
        rules.isSundayCheckInPending(
          journey: journey,
          weeklyReflections: workspace.weeklyReflections,
          now: now,
        );

    final weeklyMetrics = journey != null
        ? metrics.evaluateWeeklyCommitment(
            journey: journey,
            sessions: workspace.sessions,
            now: now,
          )
        : null;

    final consistencyMetrics = metrics.evaluateConsistency(
      sessions: workspace.sessions,
    );

    final recommendedCourses = courseRepo.getRecommendedForJourney(
      activeCategory: journey?.category,
      linkedCourseId: journey?.resource.courseId,
      limit: 2,
    );

    String? linkedCourseBadge;
    if (journey?.resource.courseId != null) {
      final linked = courseRepo.getCourseById(journey!.resource.courseId);
      if (linked != null) {
        final prog = coursesState.progressFor(linked.id);
        final done = prog?.completedWeeks.length ?? 0;
        linkedCourseBadge = '${linked.id} · $done/${linked.totalWeeks} wks';
      }
    }

    final daysLeft = journey != null
        ? DateTimeUtils.dateOnly(
            journey.targetCompletionDate,
          ).difference(DateTimeUtils.dateOnly(now)).inDays.clamp(0, 9999)
        : 0;

    return Scaffold(
      backgroundColor: const Color(0xFF061C19),
      body: FinishXAmbientBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: FinishXColors.kineticMint,
            backgroundColor: FinishXColors.cardSurface,
            onRefresh: () async {
              await ref
                  .read(journeyWorkspaceProvider.notifier)
                  .reconcileTimeline();
              await ref.read(groupControllerProvider.notifier).refreshMyGroup();
              await ref
                  .read(groupControllerProvider.notifier)
                  .refreshMyAssignedTasks();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(
                top: FinishXSpacing.md,
                bottom: 112,
              ),
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Minimalist Top Header matching Screenshot 3
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${DateTimeUtils.greetingForTime(now)}, ',
                                    style: textTheme.headlineMedium?.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      user?.displayName ?? 'Finisher',
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.headlineMedium?.copyWith(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    ' 👋',
                                    style: TextStyle(fontSize: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${DateTimeUtils.weekdayShortName(now.weekday)}, ${DateTimeUtils.formatMediumDate(now)}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFA8C1B8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: FinishXColors.cardSurface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: FinishXColors.kineticMint.withValues(
                                alpha: 0.22,
                              ),
                            ),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: 'Notifications',
                            onPressed: () => context.push('/notifications'),
                            icon: Badge(
                              isLabelVisible: unreadCount > 0,
                              backgroundColor: FinishXColors.kineticMint,
                              textColor: FinishXColors.darkBg,
                              label: Text('$unreadCount'),
                              child: const Icon(
                                Icons.notifications_none_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => context.push('/profile'),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: FinishXColors.kineticMint.withValues(
                                  alpha: 0.75,
                                ),
                                width: 1.8,
                              ),
                            ),
                            child: FinishXUserAvatar(
                              initials: user?.initials ?? 'FX',
                              avatarUrl: user?.avatarUrl,
                              radius: 16,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (archiveQueue.queue.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => context.push('/queue'),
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
                              'Queue (${archiveQueue.queue.length})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: FinishXColors.kineticMint,
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: FinishXColors.kineticMint,
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),

                    if (auth.showWelcomeBackBanner && journey != null) ...[
                      FinishXCard(
                        variant: FinishXCardVariant.mintTint,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.waving_hand_outlined,
                              size: 18,
                              color: FinishXColors.kineticMint,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Welcome back, ${user?.firstName ?? 'friend'}.',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close_rounded, size: 17),
                              onPressed: () => ref
                                  .read(authControllerProvider.notifier)
                                  .dismissWelcomeBack(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (journey == null) ...[
                      FinishXEmptyState(
                        icon: Icons.flag_outlined,
                        title: 'Ready for your next commitment',
                        description: archiveQueue.queue.isNotEmpty
                            ? 'You have ${archiveQueue.queue.length} queued ${archiveQueue.queue.length == 1 ? 'journey' : 'journeys'}.'
                            : 'Start one focused journey or choose a course below.',
                        actionLabel: archiveQueue.queue.isNotEmpty
                            ? 'Open Journey Queue'
                            : 'Create New Journey',
                        onAction: () {
                          if (archiveQueue.queue.isNotEmpty) {
                            context.push('/queue');
                          } else {
                            ref
                                .read(journeyWizardProvider.notifier)
                                .reset(isQueueMode: false);
                            context.push('/wizard');
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                    ] else ...[
                      if (showMissedBanner) ...[
                        SupportiveMissedSessionBanner(
                          missedSession: unresolvedMissed,
                          onCatchUpNow: () async {
                            await ref
                                .read(journeyWorkspaceProvider.notifier)
                                .startCatchUpSession(unresolvedMissed.id);
                            if (context.mounted) {
                              context.push('/focus');
                            }
                          },
                          onResumeMyJourney: () {
                            ref
                                .read(journeyWorkspaceProvider.notifier)
                                .acknowledgeMissedSession(unresolvedMissed.id);
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      if (sundayCheckInPending) ...[
                        FinishXCard(
                          variant: FinishXCardVariant.mintTint,
                          onTap: () => context.push('/weekly-checkin'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_stories_outlined,
                                size: 20,
                                color: FinishXColors.kineticMint,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Sunday Weekly Check-In',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: FinishXColors.kineticMint,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // 1. Glowing Emerald Wave Hero Journey Card
                      ActiveJourneyDashboardCard(
                        journey: journey,
                        linkedCourseBadge: linkedCourseBadge,
                        progress: metrics.evaluateJourneyProgress(
                          journey: journey,
                          sessions: workspace.sessions,
                        ),
                        weeklyCompleted: weeklyMetrics?.completedThisWeek ?? 0,
                        weeklyTarget: weeklyMetrics?.targetThisWeek ?? 3,
                        totalMinutesSpent: workspace.sessions
                            .where((s) => s.status == SessionStatus.completed)
                            .fold<int>(
                              0,
                              (acc, s) => acc + s.durationMinutes,
                            ),
                        consistencyPercentage:
                            consistencyMetrics.consistencyPercentage,
                        daysLeft: daysLeft,
                        onTap: () => context.go('/journey'),
                      ),
                      const SizedBox(height: 12),

                      // 2. Compact Next Session Row
                      NextCommitmentHeroCard(
                        journey: journey,
                        nextSession: nextSession,
                        now: now,
                        onStartSession: () async {
                          // If a session is already running, simply open Focus Mode
                          // to view the live progress gauge without restarting or re-notifying.
                          if (workspace.activeInProgressSession != null) {
                            if (context.mounted) {
                              context.push('/focus');
                            }
                            return;
                          }
                          await ref
                              .read(journeyWorkspaceProvider.notifier)
                              .startSession(sessionId: nextSession?.id);
                          if (context.mounted) {
                            context.push('/focus');
                          }
                        },
                        onResumeJourney: () => context.go('/journey'),
                      ),
                      const SizedBox(height: 14),
                    ],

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
                      const SizedBox(height: 18),
                    ] else if (journey != null)
                      const SizedBox(height: 8),

                    // 3. Continue Learning Section matching Screenshot 3
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Continue Learning',
                          style: TextStyle(
                            fontFamily: FinishXTypography.headingFont,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/courses'),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                              SizedBox(width: 4),
                              Text(
                                '→',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recommendedCourses.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 162,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 12,
                          ),
                      itemBuilder: (context, index) {
                        final course = recommendedCourses[index];
                        return FinishXCourseGridCard(
                          course: course,
                          discoveryVariant: false,
                          progress: coursesState.progressFor(course.id),
                          onTap: () => context.push('/courses/${course.id}'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
