import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/courses_provider.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/theme/finishx_typography.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_empty_state.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/feed_activity.dart';
import '../../domain/models/finishx_course.dart';

class AccountabilityGroupScreen extends ConsumerStatefulWidget {
  const AccountabilityGroupScreen({super.key});

  @override
  ConsumerState<AccountabilityGroupScreen> createState() =>
      _AccountabilityGroupScreenState();
}

class _AccountabilityGroupScreenState
    extends ConsumerState<AccountabilityGroupScreen> {
  int _selectedTabIndex = 0; // 0: Activity, 1: Members

  Future<void> _showGroupPromptReplySheet({
    required BuildContext context,
    required FinishXCourse course,
    required CourseWeekBreakdown week,
  }) async {
    final ctrl = TextEditingController();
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
              const Text(
                'FINISHX AUTO GROUP DISCUSSION PROMPT',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: FinishXColors.kineticMint,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                week.discussionPrompt,
                style: const TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 3,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText:
                      'Share a brief progress takeaway with your cohort...',
                  hintStyle: const TextStyle(color: Color(0xFF7B9B91)),
                  filled: true,
                  fillColor: const Color(0xFF153B35).withValues(alpha: 0.7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FinishXPrimaryButton(
                label: 'Share Takeaway with Group',
                useMintFill: true,
                onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupState = ref.watch(groupControllerProvider);
    final coursesState = ref.watch(coursesControllerProvider);
    final courseRepo = ref.watch(courseRepositoryProvider);
    final openJourney = ref.watch(journeyWorkspaceProvider).openJourney;
    final now = ref.watch(clockProvider)();
    final group = groupState.group;
    final textTheme = Theme.of(context).textTheme;

    ActiveCourseDiscussionContext? promptCtx = coursesState
        .activeDiscussionPromptFor(openJourney);
    if (promptCtx == null && group != null) {
      final fallback = courseRepo.getRecommendedForJourney(
        activeCategory: group.category,
        limit: 1,
      );
      if (fallback.isNotEmpty && fallback.first.weeklyBreakdowns.isNotEmpty) {
        promptCtx = ActiveCourseDiscussionContext(
          course: fallback.first,
          week: fallback.first.weeklyBreakdowns.first,
        );
      }
    }

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        backgroundColor: FinishXColors.darkBg,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              group?.name ?? 'Accountability Group',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: Colors.white,
              ),
            ),
            if (group != null)
              Row(
                children: [
                  Text(
                    '${group.category.label} · ',
                    style: const TextStyle(
                      fontSize: 12,
                      color: FinishXColors.textSecondary,
                    ),
                  ),
                  const Text(
                    'Accountability Group',
                    style: TextStyle(
                      fontSize: 12,
                      color: FinishXColors.textSecondary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: FinishXSpacing.xxl),
          child: ResponsiveContainer(
            child: group == null
                ? const FinishXEmptyState(
                    icon: Icons.groups_2_outlined,
                    title: 'No group assigned yet',
                    description:
                        'Sign your first journey commitment to be matched automatically with peers in your category.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 3 stats columns matching Screen 10 in mockup
                      FinishXCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _GroupMetricColumn(
                                icon: Icons.person_outline_rounded,
                                value: '${group.memberCount}',
                                label: 'Members',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 38,
                              color: FinishXColors.cardBorder,
                            ),
                            Expanded(
                              child: _GroupMetricColumn(
                                icon: Icons.military_tech_outlined,
                                value: group.league.label.replaceFirst(
                                  ' League',
                                  '',
                                ),
                                label: 'League',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 38,
                              color: FinishXColors.cardBorder,
                            ),
                            Expanded(
                              child: _GroupMetricColumn(
                                icon: Icons.insights_rounded,
                                value: '${group.sampleHealthScore}%',
                                label: 'Group Health',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: FinishXSpacing.md),

                      // Avatars row matching Screen 10 in mockup
                      Row(
                        children: [
                          ...group.members.take(5).map((m) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: m.isCurrentUser
                                    ? FinishXColors.kineticMint
                                    : FinishXColors.cardSurfaceLight,
                                child: Text(
                                  m.initials,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: m.isCurrentUser
                                        ? FinishXColors.darkBg
                                        : FinishXColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (group.memberCount > 5)
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: FinishXColors.cardSurfaceLight,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: FinishXColors.cardBorder,
                                ),
                              ),
                              child: Text(
                                '+${group.memberCount - 5}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: FinishXColors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: FinishXSpacing.md),

                      // Segmented Tab bar: [Activity] [Members]
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: FinishXColors.cardSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: FinishXColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            _GroupTabPill(
                              label: 'Activity',
                              isSelected: _selectedTabIndex == 0,
                              onTap: () =>
                                  setState(() => _selectedTabIndex = 0),
                            ),
                            _GroupTabPill(
                              label: 'Members',
                              isSelected: _selectedTabIndex == 1,
                              onTap: () =>
                                  setState(() => _selectedTabIndex = 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: FinishXSpacing.md),

                      // Tab Content
                      if (_selectedTabIndex == 0) ...[
                        if (promptCtx != null) ...[
                          _AutoGroupDiscussionPromptCard(
                            contextData: promptCtx,
                            onShareTakeaway: () => _showGroupPromptReplySheet(
                              context: context,
                              course: promptCtx!.course,
                              week: promptCtx.week,
                            ),
                            onOpenCourse: () => context.push(
                              '/courses/${promptCtx!.course.id}',
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        ...groupState.feed.map(
                          (activity) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _FeedActivityCard(
                              activity: activity,
                              now: now,
                              onToggleReaction: (type) {
                                ref
                                    .read(groupControllerProvider.notifier)
                                    .toggleReaction(activity.id, type);
                              },
                            ),
                          ),
                        ),
                      ] else ...[
                        FinishXCard(
                          padding: const EdgeInsets.all(FinishXSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: group.members.map((m) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: m.isCurrentUser
                                          ? FinishXColors.kineticMint
                                          : FinishXColors.cardSurfaceLight,
                                      child: Text(
                                        m.initials,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: m.isCurrentUser
                                              ? FinishXColors.darkBg
                                              : FinishXColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        m.displayName,
                                        style: textTheme.titleSmall?.copyWith(
                                          color: FinishXColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (m.isCurrentUser)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FinishXColors.mintSurface,
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                        ),
                                        child: const Text(
                                          'You',
                                          style: TextStyle(
                                            color: FinishXColors.kineticMint,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _GroupMetricColumn extends StatelessWidget {
  const _GroupMetricColumn({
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
        Icon(icon, size: 20, color: FinishXColors.kineticMint),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: FinishXColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: FinishXColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _GroupTabPill extends StatelessWidget {
  const _GroupTabPill({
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

class _FeedActivityCard extends StatelessWidget {
  const _FeedActivityCard({
    required this.activity,
    required this.now,
    required this.onToggleReaction,
  });

  final FeedActivity activity;
  final DateTime now;
  final ValueChanged<ReactionType> onToggleReaction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final (icon, iconBg) = switch (activity.type) {
      FeedActivityType.sessionCompleted => (
        Icons.check_rounded,
        FinishXColors.kineticMint.withValues(alpha: 0.18),
      ),
      FeedActivityType.consistencyStreak => (
        Icons.local_fire_department_rounded,
        const Color(0xFFF59E0B).withValues(alpha: 0.18),
      ),
      FeedActivityType.weeklyCommitmentCompleted => (
        Icons.verified_rounded,
        FinishXColors.kineticMint.withValues(alpha: 0.18),
      ),
      FeedActivityType.progressShared => (
        Icons.article_outlined,
        FinishXColors.cardSurfaceLight,
      ),
      FeedActivityType.journeyCompleted => (
        Icons.emoji_events_rounded,
        const Color(0xFFF59E0B).withValues(alpha: 0.25),
      ),
    };

    return FinishXCard(
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: FinishXColors.kineticMint),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.message,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: FinishXColors.textPrimary,
                      ),
                    ),
                    if (activity.detailText != null &&
                        activity.detailText!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: FinishXColors.cardSurfaceLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '“${activity.detailText!}”',
                          style: textTheme.bodySmall?.copyWith(
                            color: FinishXColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      DateTimeUtils.formatRelativeDateTime(
                        activity.createdAt,
                        now,
                      ),
                      style: textTheme.labelSmall?.copyWith(
                        color: FinishXColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Reaction pills
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: activity.reactions.map((reaction) {
              final active = reaction.reactedByCurrentUser;
              return InkWell(
                onTap: () => onToggleReaction(reaction.type),
                borderRadius: BorderRadius.circular(99),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? FinishXColors.kineticMint.withValues(alpha: 0.18)
                        : FinishXColors.cardSurfaceLight,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: active
                          ? FinishXColors.kineticMint
                          : FinishXColors.cardBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        reaction.type.symbol,
                        style: const TextStyle(fontSize: 13),
                      ),
                      if (reaction.count > 0) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${reaction.count}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? FinishXColors.kineticMint
                                : FinishXColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _AutoGroupDiscussionPromptCard extends StatelessWidget {
  const _AutoGroupDiscussionPromptCard({
    required this.contextData,
    required this.onShareTakeaway,
    required this.onOpenCourse,
  });

  final ActiveCourseDiscussionContext contextData;
  final VoidCallback onShareTakeaway;
  final VoidCallback onOpenCourse;

  @override
  Widget build(BuildContext context) {
    final course = contextData.course;
    final week = contextData.week;

    return FinishXCard(
      variant: FinishXCardVariant.mintTint,
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: FinishXColors.kineticMint,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'WEEKLY COHORT PROMPT · AUTO BY FINISHX',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onOpenCourse,
                child: Text(
                  '${course.id} →',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${course.title} · ${week.weekLabel} (${week.progressBoardLabel})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA8C1B8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '“${week.discussionPrompt}”',
            style: const TextStyle(
              fontFamily: FinishXTypography.headingFont,
              fontSize: 14.2,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          FinishXSecondaryButton(
            label: 'Share Takeaway with Group',
            compact: true,
            icon: Icons.groups_2_outlined,
            onPressed: onShareTakeaway,
          ),
        ],
      ),
    );
  }
}
