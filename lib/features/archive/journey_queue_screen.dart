import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/wizard_draft_provider.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_empty_state.dart';
import '../../domain/models/journey_queue_item.dart';

class JourneyQueueScreen extends ConsumerWidget {
  const JourneyQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archiveQueue = ref.watch(archiveQueueControllerProvider);
    final hasOpenJourney = ref.watch(journeyWorkspaceProvider).hasOpenJourney;
    final items = archiveQueue.queue;

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        backgroundColor: FinishXColors.darkBg,
        title: const Text(
          'Journey Queue',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Add a Journey',
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
            onPressed: () {
              ref.read(journeyWizardProvider.notifier).reset(isQueueMode: true);
              context.push('/wizard?mode=queue');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: FinishXSpacing.xl,
                  vertical: FinishXSpacing.sm,
                ),
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (items.isEmpty)
                        const FinishXEmptyState(
                          icon: Icons.layers_outlined,
                          title: 'Your queue is empty',
                          description:
                              'Plan upcoming journeys here while staying focused on one.',
                        )
                      else
                        ...items.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final isFirst = index == 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _QueueCard(
                              item: item,
                              isUpcoming: isFirst,
                              canStartNow: !hasOpenJourney,
                              onStart: () async {
                                await ref
                                    .read(journeyWorkspaceProvider.notifier)
                                    .startQueuedJourney(item);
                                if (context.mounted) {
                                  context.go('/home');
                                }
                              },
                              onRemove: () async {
                                await ref
                                    .read(
                                      archiveQueueControllerProvider.notifier,
                                    )
                                    .removeQueuedJourney(item.id);
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
            ResponsiveContainer(
              padding: const EdgeInsets.fromLTRB(
                FinishXSpacing.xl,
                FinishXSpacing.xs,
                FinishXSpacing.xl,
                FinishXSpacing.lg,
              ),
              child: FinishXPrimaryButton(
                label: 'Add a Journey',
                useMintFill: true,
                onPressed: () {
                  ref
                      .read(journeyWizardProvider.notifier)
                      .reset(isQueueMode: true);
                  context.push('/wizard?mode=queue');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({
    required this.item,
    required this.isUpcoming,
    required this.canStartNow,
    required this.onStart,
    required this.onRemove,
  });

  final JourneyQueueItem item;
  final bool isUpcoming;
  final bool canStartNow;
  final VoidCallback onStart;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FinishXCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.category.icon,
                  color: FinishXColors.kineticMint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isUpcoming
                                ? FinishXColors.kineticMint.withValues(
                                    alpha: 0.2,
                                  )
                                : FinishXColors.cardSurfaceLight,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            isUpcoming ? 'Up Next' : 'Queued',
                            style: TextStyle(
                              color: isUpcoming
                                  ? FinishXColors.kineticMint
                                  : FinishXColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.category.label} · ${DateTimeUtils.formatMediumDate(item.plannedStartDate)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: FinishXColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: FinishXColors.textSecondary,
                ),
              ),
            ],
          ),
          if (canStartNow) ...[
            const SizedBox(height: 12),
            FinishXSecondaryButton(
              label: 'Start Now',
              compact: true,
              icon: Icons.play_arrow_rounded,
              onPressed: onStart,
            ),
          ],
        ],
      ),
    );
  }
}
