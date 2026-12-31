import 'package:flutter/material.dart';

import '../../../core/theme/finishx_colors.dart';
import '../../../core/theme/finishx_spacing.dart';
import '../../../core/theme/finishx_typography.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/finishx_buttons.dart';
import '../../../core/widgets/finishx_card.dart';
import '../../../core/widgets/finishx_progress.dart';
import '../../../core/widgets/finishx_wave_card.dart';
import '../../../domain/enums/app_enums.dart';
import '../../../domain/models/journey.dart';
import '../../../domain/models/session.dart';
import '../../../domain/services/progress_metrics_service.dart';

/// 1. Hero Active Journey Card matching Screenshot 3
class ActiveJourneyDashboardCard extends StatelessWidget {
  const ActiveJourneyDashboardCard({
    super.key,
    required this.journey,
    required this.progress,
    required this.weeklyCompleted,
    required this.weeklyTarget,
    required this.totalMinutesSpent,
    required this.consistencyPercentage,
    required this.daysLeft,
    required this.onTap,
    this.linkedCourseBadge,
  });

  final Journey journey;
  final JourneyProgressSnapshot progress;
  final int weeklyCompleted;
  final int weeklyTarget;
  final int totalMinutesSpent;
  final int consistencyPercentage;
  final int daysLeft;
  final VoidCallback onTap;
  final String? linkedCourseBadge;

  String get _hoursLabel {
    if (totalMinutesSpent <= 0) return '0h';
    if (totalMinutesSpent < 60) return '${totalMinutesSpent}m';
    final hrs = totalMinutesSpent / 60.0;
    final formatted = hrs == hrs.roundToDouble()
        ? hrs.toInt().toString()
        : hrs.toStringAsFixed(1);
    return '${formatted}h';
  }

  @override
  Widget build(BuildContext context) {
    return FinishXWaveCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  journey.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: FinishXTypography.headingFont,
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ),
              if (linkedCourseBadge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: FinishXColors.kineticMint.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    linkedCourseBadge!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: FinishXColors.kineticMint,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 13.5,
                color: Color(0xFFA8C1B8),
              ),
              const SizedBox(width: 6),
              Text(
                '${DateTimeUtils.formatShortDate(journey.startDate)} – ${DateTimeUtils.formatMediumDate(journey.targetCompletionDate)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFA8C1B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '${progress.percentage}%',
                style: const TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  height: 1.0,
                  color: FinishXColors.kineticMint,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: FinishXProgressBar(
                  value: progress.measurableRatio,
                  height: 8,
                  trackColor: const Color(0xFF061C19).withValues(alpha: 0.8),
                  progressColor: FinishXColors.kineticMint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroStatColumn(
                  value: '$weeklyCompleted/$weeklyTarget',
                  label: 'This Week',
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _HeroStatColumn(
                  value: _hoursLabel,
                  label: 'Hours',
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _HeroStatColumn(
                  value: '$consistencyPercentage%',
                  label: 'Consistency',
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Expanded(
                child: _HeroStatColumn(
                  value: '$daysLeft',
                  label: 'Days Left',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStatColumn extends StatelessWidget {
  const _HeroStatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: FinishXTypography.headingFont,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFFA8C1B8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/// 2. Compact Next Session Bar matching Screenshot 3
class NextCommitmentHeroCard extends StatelessWidget {
  const NextCommitmentHeroCard({
    super.key,
    required this.journey,
    required this.nextSession,
    required this.now,
    required this.onStartSession,
    required this.onResumeJourney,
  });

  final Journey journey;
  final Session? nextSession;
  final DateTime now;
  final VoidCallback onStartSession;
  final VoidCallback onResumeJourney;

  @override
  Widget build(BuildContext context) {
    if (journey.status == JourneyStatus.paused) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0B231E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: FinishXColors.kineticMint.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.pause_circle_outline_rounded,
              color: FinishXColors.kineticMint,
              size: 22,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Journey paused',
                style: TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: onResumeJourney,
              style: ElevatedButton.styleFrom(
                backgroundColor: FinishXColors.kineticMint,
                foregroundColor: const Color(0xFF061C19),
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 17),
              label: const Text(
                'Resume',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
              ),
            ),
          ],
        ),
      );
    }

    final session = nextSession;
    final isInProgress = session?.status == SessionStatus.inProgress;
    final countdown = session != null
        ? DateTimeUtils.formatCountdown(
            session.plannedStartDateTime.difference(now),
          )
        : 'Ready';

    String scheduleLine = 'Ready when you are';
    if (session != null) {
      final dayLabel = DateTimeUtils.isSameDay(session.scheduledDate, now)
          ? 'Today'
          : DateTimeUtils.weekdayShortName(session.scheduledDate.weekday);
      final range = DateTimeUtils.formatTimeRange(
        session.plannedStartHour,
        session.plannedStartMinute,
        session.plannedEndHour,
        session.plannedEndMinute,
      );
      scheduleLine = '$dayLabel, $range';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A211D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: FinishXColors.kineticMint.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: FinishXColors.kineticMint,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isInProgress ? 'Session In Progress' : 'Next Session',
                      style: const TextStyle(
                        fontFamily: FinishXTypography.headingFont,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isInProgress ? 'Active' : countdown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: FinishXColors.kineticMint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  scheduleLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFA8C1B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: onStartSession,
            style: ElevatedButton.styleFrom(
              backgroundColor: FinishXColors.kineticMint,
              foregroundColor: const Color(0xFF061C19),
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
              elevation: 0,
            ),
            icon: Icon(
              isInProgress
                  ? Icons.visibility_outlined
                  : Icons.play_arrow_rounded,
              size: 16,
            ),
            label: Text(
              isInProgress ? 'View' : 'Start',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Supportive missed-session recovery banner with direct Catch Up option
class SupportiveMissedSessionBanner extends StatelessWidget {
  const SupportiveMissedSessionBanner({
    super.key,
    required this.missedSession,
    required this.onResumeMyJourney,
    this.onCatchUpNow,
  });

  final Session missedSession;
  final VoidCallback onResumeMyJourney;
  final VoidCallback? onCatchUpNow;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FinishXCard(
      variant: FinishXCardVariant.supportiveBrick,
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_outline_rounded,
                size: 18,
                color: Color(0xFFE9A89F),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Missed session · ${DateTimeUtils.formatShortDayDate(missedSession.scheduledDate)}',
                  style: textTheme.labelMedium?.copyWith(
                    color: const Color(0xFFE9A89F),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            "One missed session doesn't define your journey. You can catch up now before your next commitment.",
            style: textTheme.bodyMedium?.copyWith(
              color: FinishXColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: FinishXSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (onCatchUpNow != null)
                FinishXPrimaryButton(
                  label: 'Catch Up Now',
                  icon: Icons.bolt_rounded,
                  useMintFill: true,
                  compact: true,
                  onPressed: onCatchUpNow,
                ),
              FinishXSecondaryButton(
                label: 'Resume My Journey',
                compact: true,
                onPressed: onResumeMyJourney,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
