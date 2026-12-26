import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers/app_providers.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_empty_state.dart';
import '../../domain/models/journey_archive.dart';

class JourneyArchiveScreen extends ConsumerStatefulWidget {
  const JourneyArchiveScreen({super.key});

  @override
  ConsumerState<JourneyArchiveScreen> createState() =>
      _JourneyArchiveScreenState();
}

class _JourneyArchiveScreenState extends ConsumerState<JourneyArchiveScreen> {
  int _filterIndex = 0; // 0: Completed, 1: Cancelled, 2: All

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(archiveQueueControllerProvider);

    final filtered = state.archives.where((a) {
      if (_filterIndex == 0) return !a.isCancelled;
      if (_filterIndex == 1) return a.isCancelled;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        backgroundColor: FinishXColors.darkBg,
        title: const Text(
          'Journey Archive',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Queue',
            icon: const Icon(Icons.layers_outlined, color: Colors.white),
            onPressed: () => context.push('/queue'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: FinishXSpacing.xl,
            vertical: FinishXSpacing.sm,
          ),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildFilterPill('Completed', 0),
                    const SizedBox(width: 8),
                    _buildFilterPill('Cancelled', 1),
                    const SizedBox(width: 8),
                    _buildFilterPill('All', 2),
                  ],
                ),
                const SizedBox(height: FinishXSpacing.lg),
                if (filtered.isEmpty)
                  FinishXEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: _filterIndex == 1
                        ? 'No cancelled journeys'
                        : 'No archived journeys yet',
                    description: _filterIndex == 1
                        ? 'Cancelled journeys will appear here.'
                        : 'Completed journeys are permanently saved here.',
                  )
                else
                  ...filtered.map(
                    (archive) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ArchiveCard(
                        archive: archive,
                        onTap: () => context.push('/archive/${archive.id}'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label, int index) {
    final isSelected = _filterIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _filterIndex = index),
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? FinishXColors.kineticMint
                : FinishXColors.cardSurface,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: isSelected
                  ? FinishXColors.kineticMint
                  : FinishXColors.cardBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFF091815)
                  : FinishXColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArchiveCard extends StatelessWidget {
  const _ArchiveCard({required this.archive, required this.onTap});

  final JourneyArchive archive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FinishXCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: FinishXColors.kineticMint.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              archive.journey.category.icon,
              color: FinishXColors.kineticMint,
              size: 20,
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
                        archive.journey.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: FinishXColors.textSecondary,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateTimeUtils.formatMediumDate(archive.journey.startDate)} – ${DateTimeUtils.formatMediumDate(archive.archivedAt)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: FinishXColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '${archive.durationDays} days',
                      style: const TextStyle(
                        color: FinishXColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      '${archive.completedSessionsCount} sessions',
                      style: const TextStyle(
                        color: FinishXColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      '${archive.consistencyPercentage}%',
                      style: const TextStyle(
                        color: FinishXColors.kineticMint,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ArchiveDetailScreen extends ConsumerWidget {
  const ArchiveDetailScreen({super.key, required this.archiveId});

  final String archiveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archives = ref.watch(archiveQueueControllerProvider).archives;
    final archive = archives.cast<JourneyArchive?>().firstWhere(
      (a) => a?.id == archiveId,
      orElse: () => null,
    );

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        backgroundColor: FinishXColors.darkBg,
        title: Text(archive?.journey.name ?? 'Archived Journey'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(FinishXSpacing.lg),
          child: archive == null
              ? const FinishXEmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Archive not found',
                  description: 'This journey record could not be loaded.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FinishXCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            archive.journey.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${DateTimeUtils.formatMediumDate(archive.journey.startDate)} – ${DateTimeUtils.formatMediumDate(archive.archivedAt)}',
                            style: const TextStyle(
                              color: FinishXColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${archive.durationDays} days',
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                '${archive.completedSessionsCount} sessions',
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                '${archive.consistencyPercentage}% consistency',
                                style: const TextStyle(
                                  color: FinishXColors.kineticMint,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
