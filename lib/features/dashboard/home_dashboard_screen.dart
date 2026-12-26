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
import '../../core/widgets/finishx_sync_banner.dart';
import '../courses/widgets/course_grid_card.dart';
import 'widgets/dashboard_cards.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final workspace = ref.watch(journeyWorkspaceProvider);
    final groupState = ref.watch(groupControllerProvider);
    final archiveQueue = ref.watch(archiveQueueControllerProvider);
    final notifications = ref.watch(notificationsControllerProvider);
    final syncStatus = ref.watch(syncControllerProvider);
    final coursesState = ref.watch(coursesControllerProvider);
    final courseRepo = ref.watch(courseRepositoryProvider);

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
      limit: 4,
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
                    // Top Header matching Stitch finishx_home_dashboard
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
                                      fontSize: 21,
                                      fontWeight: FontWeight.w800,
                                      color: FinishXColors.textPrimary,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      user?.displayName ?? 'Finisher',
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.headlineMedium?.copyWith(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w800,
                                        color: FinishXColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    '. 👋',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${DateTimeUtils.weekdayShortName(now.weekday)}, ${DateTimeUtils.formatMediumDate(now)}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFFA8C1B8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Notification bell in glass circle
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
                        // Avatar with Kinetic Mint ring matching Stitch screenshot
                        InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => context.push('/profile'),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: FinishXColors.kineticMint.withValues(
                                  alpha: 0.55,
                                ),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 17,
                              backgroundColor: FinishXColors.cardSurfaceLight,
                              child: Text(
                                user?.initials ?? 'FX',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Sync Pill & Queue status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: FinishXSyncPill(
                            status: syncStatus,
                            onTap: () => context.push('/profile'),
                          ),
                        ),
                        if (archiveQueue.queue.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => context.push('/queue'),
                            icon: const Icon(
                              Icons.layers_outlined,
                              size: 16,
                              color: FinishXColors.kineticMint,
                            ),
                            label: Text(
                              'Queue (${archiveQueue.queue.length})',
                              style: const TextStyle(
                                color: FinishXColors.kineticMint,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Welcome Back supportive banner after >=3 days inactivity
                    if (auth.showWelcomeBackBanner && journey != null) ...[
                      FinishXCard(
                        variant: FinishXCardVariant.mintTint,
                        padding: const EdgeInsets.all(FinishXSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.waving_hand_outlined,
                              size: 20,
                              color: FinishXColors.kineticMint,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back, ${user?.firstName ?? 'friend'}.',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: FinishXColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Pick up calmly from your next scheduled commitment below.',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: FinishXColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () => ref
                                  .read(authControllerProvider.notifier)
                                  .dismissWelcomeBack(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: FinishXSpacing.md),
                    ],

                    // Empty state if no active journey is running
                    if (journey == null) ...[
                      FinishXEmptyState(
                        icon: Icons.flag_outlined,
                        title: 'Ready for your next commitment',
                        description: archiveQueue.queue.isNotEmpty
                            ? 'You have ${archiveQueue.queue.length} planned ${archiveQueue.queue.length == 1 ? 'journey' : 'journeys'} waiting in your Journey Queue.'
                            : 'Start one meaningful journey or choose a FinishX course below.',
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
                      // Missed session recovery card
                      if (showMissedBanner) ...[
                        SupportiveMissedSessionBanner(
                          missedSession: unresolvedMissed,
                          onResumeMyJourney: () {
                            ref
                                .read(journeyWorkspaceProvider.notifier)
                                .acknowledgeMissedSession(unresolvedMissed.id);
                          },
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Sunday Weekly Check-In invitation banner
                      if (sundayCheckInPending) ...[
                        FinishXCard(
                          variant: FinishXCardVariant.mintTint,
                          onTap: () => context.push('/weekly-checkin'),
                          padding: const EdgeInsets.all(FinishXSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: FinishXColors.kineticMint.withValues(
                                    alpha: 0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.auto_stories_outlined,
                                  size: 20,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sunday Weekly Check-In',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: FinishXColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Reflect on your week in under 1 minute.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: FinishXColors.textSecondary,
                                      ),
                                    ),
                                  ],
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

                      // 1. My Active Journey Card (matching Stitch finishx_home_dashboard)
                      ActiveJourneyDashboardCard(
                        journey: journey,
                        linkedCourseBadge: linkedCourseBadge,
                        progress: metrics.evaluateJourneyProgress(
                          journey: journey,
                          sessions: workspace.sessions,
                        ),
                        onTap: () => context.go('/journey'),
                      ),
                      const SizedBox(height: 14),

                      // 2. Next Commitment Hero Card (matching Stitch finishx_home_dashboard)
                      NextCommitmentHeroCard(
                        journey: journey,
                        nextSession: nextSession,
                        now: now,
                        onStartSession: () async {
                          await ref
                              .read(journeyWorkspaceProvider.notifier)
                              .startSession(sessionId: nextSession?.id);
                          if (context.mounted) {
                            context.push('/focus');
                          }
                        },
                        onResumeJourney: () => context.go('/journey'),
                        onAdjustSchedule: () => context.go('/journey'),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // 3. Courses for You Section (exact layout from Stitch finishx_home_dashboard)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Courses for You',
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
                                'Explore Courses',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                              SizedBox(width: 4),
                              Text(
                                '→',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: FinishXColors.kineticMint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Continue learning and build new skills for your journey.',
                      style: TextStyle(fontSize: 12, color: Color(0xFFA8C1B8)),
                    ),
                    const SizedBox(height: 12),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recommendedCourses.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 212,
                            crossAxisSpacing: 12,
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

                    // 4. Weekly & Group Accountability Summary below Courses for You
                    if (journey != null) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: ThisWeekDashboardCard(
                              completedCount:
                                  weeklyMetrics?.completedThisWeek ?? 0,
                              targetCount: weeklyMetrics?.targetThisWeek ?? 3,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ConsistencyDashboardCard(
                              consistencyPercentage:
                                  consistencyMetrics.consistencyPercentage,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (groupState.group != null)
                        GroupSummaryDashboardCard(
                          group: groupState.group!,
                          health: metrics.evaluateGroupHealth(
                            groupState.group!,
                          ),
                          onViewGroup: () => context.go('/group'),
                        ),
                    ],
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
