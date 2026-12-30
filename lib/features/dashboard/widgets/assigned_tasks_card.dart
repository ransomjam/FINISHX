import 'package:flutter/material.dart';

import '../../../core/theme/finishx_colors.dart';
import '../../../core/theme/finishx_spacing.dart';
import '../../../core/theme/finishx_typography.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/widgets/finishx_card.dart';
import '../../../domain/models/group_task.dart';

/// Minimalistic card showing group tasks assigned to the current user so they
/// automatically become part of their personal activities.
class AssignedTasksActivityCard extends StatelessWidget {
  const AssignedTasksActivityCard({
    super.key,
    required this.tasks,
    required this.onToggleTask,
    this.onOpenGroup,
  });

  final List<GroupTask> tasks;
  final Future<void> Function(GroupTask task) onToggleTask;
  final VoidCallback? onOpenGroup;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    final pending = tasks.where((t) => !t.isCompleted).toList();
    final completed = tasks.where((t) => t.isCompleted).toList();
    // Show pending first, plus up to 2 recently completed so the card stays minimal
    final visible = [...pending, ...completed.take(2)];

    return FinishXCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.task_alt_rounded,
                size: 17,
                color: FinishXColors.kineticMint,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Assigned Activities',
                  style: TextStyle(
                    fontFamily: FinishXTypography.headingFont,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  pending.isEmpty ? 'All done' : '${pending.length} left',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: FinishXColors.kineticMint,
                  ),
                ),
              ),
              if (onOpenGroup != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onOpenGroup,
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: FinishXColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: FinishXSpacing.xs),
          ...visible.map((task) {
            final dueLabel = task.dueDate != null
                ? ' · Due ${DateTimeUtils.formatShortDate(task.dueDate!)}'
                : '';
            return InkWell(
              onTap: () => onToggleTask(task),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        task.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 19,
                        color: task.isCompleted
                            ? FinishXColors.kineticMint
                            : FinishXColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: task.isCompleted
                                  ? FinishXColors.textMuted
                                  : Colors.white,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '${task.groupName}$dueLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: FinishXColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
