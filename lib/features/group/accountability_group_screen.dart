import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/app_providers.dart';
import '../../application/providers/courses_provider.dart';
import '../../core/theme/finishx_colors.dart';
import '../../core/theme/finishx_spacing.dart';
import '../../core/theme/finishx_typography.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/finishx_buttons.dart';
import '../../core/widgets/finishx_card.dart';
import '../../core/widgets/finishx_empty_state.dart';
import '../../core/widgets/finishx_user_avatar.dart';
import '../../data/repositories/group_repository.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/accountability_group.dart';
import '../../domain/models/feed_activity.dart';
import '../../domain/models/group_message.dart';
import '../../domain/models/group_task.dart';
import '../courses/widgets/course_grid_card.dart';

/// Unified timeline item for WhatsApp-style live chat + inline system pills.
class _ChatTimelineEntry {
  const _ChatTimelineEntry.message(this.message)
    : activity = null,
      timestamp = null;

  const _ChatTimelineEntry.event(this.activity)
    : message = null,
      timestamp = null;

  final GroupMessage? message;
  final FeedActivity? activity;
  final DateTime? timestamp;

  DateTime get createdAt =>
      message?.createdAt ?? activity?.createdAt ?? DateTime.now();
}

class AccountabilityGroupScreen extends ConsumerStatefulWidget {
  const AccountabilityGroupScreen({super.key});

  @override
  ConsumerState<AccountabilityGroupScreen> createState() =>
      _AccountabilityGroupScreenState();
}

class _AccountabilityGroupScreenState
    extends ConsumerState<AccountabilityGroupScreen> {
  int _spaceIndex = 0; // 0: My Group (WhatsApp Chat), 1: Explore Groups
  final _messageCtrl = TextEditingController();
  final _messageFocus = FocusNode();
  final _chatScrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  JourneyCategory? _discoverCategory;
  bool _isSendingMessage = false;
  bool _dismissedQuickCheckIn = false;
  String? _joiningGroupId;
  Timer? _chatPollTimer;
  Timer? _coachFollowUpTimer;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(groupControllerProvider.notifier).refreshMyGroup();
      ref.read(groupControllerProvider.notifier).loadDiscoverGroups();
    });
    _chatPollTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted || _spaceIndex != 0) return;
      ref.read(groupControllerProvider.notifier).refreshMyGroup();
    });
  }

  @override
  void dispose() {
    _chatPollTimer?.cancel();
    _coachFollowUpTimer?.cancel();
    _messageCtrl.dispose();
    _messageFocus.dispose();
    _chatScrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollCtrl.hasClients) {
        _chatScrollCtrl.animateTo(
          _chatScrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(AccountabilityGroup group, {String? overrideText}) async {
    final text = (overrideText ?? _messageCtrl.text).trim();
    final user = ref.read(authControllerProvider).user;
    if (text.isEmpty || user == null || _isSendingMessage) return;

    setState(() => _isSendingMessage = true);
    if (overrideText == null) _messageCtrl.clear();
    try {
      await ref
          .read(groupControllerProvider.notifier)
          .sendMessage(
            groupId: group.id,
            content: text,
            user: user,
            now: ref.read(clockProvider)(),
          );
      _scrollToBottom();
      // Gently refresh a few seconds later so FinishX Coach's reply appears live
      _coachFollowUpTimer?.cancel();
      _coachFollowUpTimer = Timer(const Duration(seconds: 5), () {
        if (!mounted || _spaceIndex != 0) return;
        ref.read(groupControllerProvider.notifier).refreshMyGroup();
        _coachFollowUpTimer = Timer(const Duration(seconds: 5), () {
          if (!mounted || _spaceIndex != 0) return;
          ref.read(groupControllerProvider.notifier).refreshMyGroup();
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSendingMessage = false);
    }
  }

  Future<void> _joinGroup(AccountabilityGroup group) async {
    setState(() => _joiningGroupId = group.id);
    try {
      await ref.read(groupControllerProvider.notifier).joinGroup(group.id);
      if (!mounted) return;
      setState(() => _spaceIndex = 0);
      _scrollToBottom();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Joined ${group.name}')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _joiningGroupId = null);
    }
  }

  bool _isAdminFor(AccountabilityGroup group) {
    if (group.isCurrentUserAdmin) return true;
    final humans = group.members.where((m) => !m.isAi).toList();
    return humans.length == 1 && humans.first.isCurrentUser;
  }

  Future<void> _openAddMemberDialog(AccountabilityGroup group) async {
    final inviteCtrl = TextEditingController();
    bool isInviting = false;
    String? errorMsg;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF0E2621),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: FinishXColors.cardBorder),
          ),
          title: Text(
            'Add to ${group.name}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 17.5,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: inviteCtrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Email or username',
                  hintStyle: const TextStyle(
                    color: FinishXColors.textMuted,
                    fontSize: 13.5,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF071D19),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: FinishXColors.cardBorder,
                    ),
                  ),
                ),
              ),
              if (errorMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorMsg!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFE08D82),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isInviting ? null : () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: FinishXColors.kineticMint,
                foregroundColor: const Color(0xFF061C19),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: isInviting
                  ? null
                  : () async {
                      final raw = inviteCtrl.text.trim();
                      if (raw.length < 2) return;
                      setDialogState(() {
                        isInviting = true;
                        errorMsg = null;
                      });
                      try {
                        await ref
                            .read(groupControllerProvider.notifier)
                            .addMemberByIdentifier(
                              groupId: group.id,
                              identifier: raw,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop(true);
                      } catch (e) {
                        setDialogState(() {
                          isInviting = false;
                          errorMsg = e
                              .toString()
                              .replaceFirst('Exception: ', '');
                        });
                      }
                    },
              child: isInviting
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF061C19),
                      ),
                    )
                  : const Text(
                      'Add Member',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ],
        ),
      ),
    );

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Member added to ${group.name}')),
      );
    }
  }

  Future<void> _openGroupInfoSheet(AccountabilityGroup initialGroup) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A201C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final liveState = sheetRef.watch(groupControllerProvider);
          final group = liveState.group?.id == initialGroup.id
              ? liveState.group!
              : initialGroup;
          final pendingTasksCount = liveState.tasks
              .where((t) => t.groupId == group.id && !t.isCompleted)
              .length;

          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              return DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.68,
                minChildSize: 0.45,
                maxChildSize: 0.9,
                builder: (ctx, scrollCtrl) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    MediaQuery.of(ctx).viewInsets.bottom + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: FinishXColors.cardBorder,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            style: const TextStyle(
                              fontFamily: FinishXTypography.headingFont,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${group.category.label} · ${group.memberCount} ${group.memberCount == 1 ? 'member' : 'members'} · ${group.isPublic ? 'Public' : 'Private'}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFFA8C1B8),
                            ),
                          ),
                        ],
                      ),
                      if (group.description != null &&
                          group.description!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          group.description!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'MEMBERS (${group.members.length})',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: FinishXColors.kineticMint,
                              ),
                            ),
                          ),
                          if (_isAdminFor(group)) ...[
                            InkWell(
                              onTap: () {
                                Navigator.of(ctx).pop();
                                _openAddMemberDialog(group);
                              },
                              borderRadius: BorderRadius.circular(99),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: FinishXColors.kineticMint.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: FinishXColors.kineticMint.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_add_alt_1_outlined,
                                      size: 14,
                                      color: FinishXColors.kineticMint,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Add',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: FinishXColors.kineticMint,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          InkWell(
                            onTap: () {
                              Navigator.of(ctx).pop();
                              _openGroupTasksSheet(group);
                            },
                            borderRadius: BorderRadius.circular(99),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: FinishXColors.kineticMint.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: FinishXColors.kineticMint.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.checklist_rounded,
                                    size: 14,
                                    color: FinishXColors.kineticMint,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    pendingTasksCount > 0
                                        ? 'Tasks ($pendingTasksCount)'
                                        : 'Tasks',
                                    style: const TextStyle(
                                      fontSize: 11.5,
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
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollCtrl,
                          itemCount: group.members.length,
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          itemBuilder: (_, index) {
                            final m = group.members[index];
                            final canRemove =
                                _isAdminFor(group) &&
                                !m.isAi &&
                                !m.isCurrentUser;
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: m.isAi
                                  ? const _CoachAvatar(radius: 18)
                                  : FinishXUserAvatar(
                                      initials: m.initials,
                                      avatarUrl: m.avatarUrl,
                                      radius: 18,
                                      highlightCurrentUser: m.isCurrentUser,
                                    ),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      m.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  if (m.isAi) ...[
                                    const SizedBox(width: 6),
                                    const _SubtleAiBadge(),
                                  ] else if (m.isAdmin) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: const Text(
                                        'Admin',
                                        style: TextStyle(
                                          color: Color(0xFFC2D8D0),
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              subtitle: m.isAi
                                  ? const Text(
                                      'Group accountability companion',
                                      style: TextStyle(
                                        color: Color(0xFF8FB0A6),
                                        fontSize: 11.5,
                                      ),
                                    )
                                  : null,
                              trailing: m.isCurrentUser
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FinishXColors.kineticMint
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: const Text(
                                        'You',
                                        style: TextStyle(
                                          color: FinishXColors.kineticMint,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    )
                                  : canRemove
                                      ? IconButton(
                                          tooltip: 'Remove member',
                                          icon: const Icon(
                                            Icons.person_remove_outlined,
                                            size: 19,
                                            color: FinishXColors.mutedBrick,
                                          ),
                                          onPressed: () async {
                                            final confirmed =
                                                await showDialog<bool>(
                                                  context: ctx,
                                                  builder: (dCtx) => AlertDialog(
                                                    backgroundColor:
                                                        const Color(0xFF0E2621),
                                                    title: const Text(
                                                      'Remove member?',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                    content: Text(
                                                      'Remove ${m.displayName} from ${group.name}?',
                                                      style: const TextStyle(
                                                        color: Colors.white70,
                                                      ),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              dCtx,
                                                            ).pop(false),
                                                        child: const Text(
                                                          'Cancel',
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(
                                                              dCtx,
                                                            ).pop(true),
                                                        child: const Text(
                                                          'Remove',
                                                          style: TextStyle(
                                                            color: FinishXColors
                                                                .mutedBrick,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                            if (confirmed == true) {
                                              try {
                                                await ref
                                                    .read(
                                                      groupControllerProvider
                                                          .notifier,
                                                    )
                                                    .removeMember(
                                                      groupId: group.id,
                                                      memberUserId: m.id,
                                                    );
                                              } catch (e) {
                                                if (ctx.mounted) {
                                                  ScaffoldMessenger.of(
                                                    ctx,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        e.toString(),
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                            }
                                          },
                                        )
                                      : null,
                            );
                          },
                        ),
                      ),
                      if (_isAdminFor(group)) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: FinishXColors.mutedBrick,
                              side: BorderSide(
                                color: FinishXColors.mutedBrick.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Delete Group',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: ctx,
                                builder: (dCtx) => AlertDialog(
                                  backgroundColor: const Color(0xFF0E2621),
                                  title: const Text(
                                    'Delete group?',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  content: Text(
                                    'This permanently deletes "${group.name}", its chat history, and its group tasks.',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(dCtx).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(dCtx).pop(true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(
                                          color: FinishXColors.mutedBrick,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                try {
                                  await ref
                                      .read(groupControllerProvider.notifier)
                                      .deleteGroup(group.id);
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Deleted ${group.name}'),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openGroupTasksSheet(AccountabilityGroup initialGroup) async {
    final titleCtrl = TextEditingController();
    final queuedTitles = <String>[];
    String? selectedAssigneeId;
    DateTime? selectedDueDate;
    bool showAssignForm = ref
        .read(groupControllerProvider)
        .tasks
        .where((t) => t.groupId == initialGroup.id)
        .isEmpty;
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A201C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final liveState = sheetRef.watch(groupControllerProvider);
          final currentUserId = sheetRef.watch(authControllerProvider).user?.id;
          final group = liveState.group?.id == initialGroup.id
              ? liveState.group!
              : initialGroup;
          final tasks = liveState.tasks
              .where((t) => t.groupId == group.id)
              .toList();
          final humanMembers = group.members.where((m) => !m.isAi).toList();
          final pendingCount = tasks.where((t) => !t.isCompleted).length;

          return StatefulBuilder(
            builder: (ctx, setSheetState) {
              return DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.70,
                minChildSize: 0.45,
                maxChildSize: 0.92,
                builder: (ctx, scrollCtrl) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    MediaQuery.of(ctx).viewInsets.bottom + 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: FinishXColors.cardBorder,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Group Tasks',
                                  style: TextStyle(
                                    fontFamily: FinishXTypography.headingFont,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  pendingCount == 0
                                      ? '${group.name} · Optional tasks'
                                      : '${group.name} · $pendingCount left',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFA8C1B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => setSheetState(
                              () => showAssignForm = !showAssignForm,
                            ),
                            borderRadius: BorderRadius.circular(99),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: showAssignForm
                                    ? FinishXColors.cardSurface
                                    : FinishXColors.kineticMint,
                                borderRadius: BorderRadius.circular(99),
                                border: showAssignForm
                                    ? Border.all(
                                        color: FinishXColors.cardBorder,
                                      )
                                    : null,
                              ),
                              child: Text(
                                showAssignForm ? 'Close' : '+ Assign',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: showAssignForm
                                      ? Colors.white70
                                      : const Color(0xFF061C19),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (showAssignForm) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: FinishXColors.cardSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: FinishXColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: titleCtrl,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (val) {
                                        final t = val.trim();
                                        if (t.length >= 2) {
                                          setSheetState(() {
                                            queuedTitles.add(t);
                                            titleCtrl.clear();
                                          });
                                        }
                                      },
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Add task (tap + to queue more)',
                                        hintStyle: const TextStyle(
                                          color: FinishXColors.textMuted,
                                          fontSize: 13,
                                        ),
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                        filled: true,
                                        fillColor: const Color(0xFF071D19),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          borderSide: const BorderSide(
                                            color: FinishXColors.cardBorder,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () {
                                      final t = titleCtrl.text.trim();
                                      if (t.length >= 2) {
                                        setSheetState(() {
                                          queuedTitles.add(t);
                                          titleCtrl.clear();
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      height: 38,
                                      width: 38,
                                      decoration: BoxDecoration(
                                        color: FinishXColors.kineticMint
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: FinishXColors.kineticMint
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.add_rounded,
                                        size: 20,
                                        color: FinishXColors.kineticMint,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (queuedTitles.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: queuedTitles.asMap().entries.map((
                                    entry,
                                  ) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0E2E27),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: FinishXColors.kineticMint
                                              .withValues(alpha: 0.28),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              entry.value,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          GestureDetector(
                                            onTap: () => setSheetState(
                                              () => queuedTitles.removeAt(
                                                entry.key,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.close_rounded,
                                              size: 14,
                                              color:
                                                  FinishXColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 32,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: const Text(
                                          'Anyone',
                                          style: TextStyle(fontSize: 11.5),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                        selected: selectedAssigneeId == null,
                                        onSelected: (_) => setSheetState(
                                          () => selectedAssigneeId = null,
                                        ),
                                      ),
                                    ),
                                    ...humanMembers.map((m) {
                                      final isSel = selectedAssigneeId == m.id;
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          right: 6,
                                        ),
                                        child: ChoiceChip(
                                          label: Text(
                                            m.isCurrentUser
                                                ? '${m.displayName.split(' ').first} (You)'
                                                : m.displayName.split(' ').first,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                            ),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          selected: isSel,
                                          onSelected: (_) => setSheetState(
                                            () => selectedAssigneeId = m.id,
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: ctx,
                                        initialDate:
                                            selectedDueDate ??
                                            DateTime.now().add(
                                              const Duration(days: 2),
                                            ),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(
                                          const Duration(days: 365),
                                        ),
                                      );
                                      if (picked != null) {
                                        setSheetState(
                                          () => selectedDueDate = picked,
                                        );
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF071D19),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: FinishXColors.cardBorder,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.event_outlined,
                                            size: 14,
                                            color: FinishXColors.kineticMint,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            selectedDueDate == null
                                                ? 'Due date (optional)'
                                                : DateTimeUtils.formatShortDate(
                                                    selectedDueDate!,
                                                  ),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          FinishXColors.kineticMint,
                                      foregroundColor: const Color(0xFF061C19),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: isSaving
                                        ? null
                                        : () async {
                                            final pendingDraft = titleCtrl.text
                                                .trim();
                                            final allTitles = <String>[
                                              ...queuedTitles,
                                              if (pendingDraft.length >= 2)
                                                pendingDraft,
                                            ];
                                            if (allTitles.isEmpty) return;
                                            setSheetState(
                                              () => isSaving = true,
                                            );
                                            try {
                                              await ref
                                                  .read(
                                                    groupControllerProvider
                                                        .notifier,
                                                  )
                                                  .createTasks(
                                                    groupId: group.id,
                                                    titles: allTitles,
                                                    assignedToUserId:
                                                        selectedAssigneeId,
                                                    dueDate: selectedDueDate,
                                                  );
                                              titleCtrl.clear();
                                              queuedTitles.clear();
                                              setSheetState(() {
                                                isSaving = false;
                                                selectedDueDate = null;
                                                showAssignForm = false;
                                              });
                                            } catch (e) {
                                              setSheetState(
                                                () => isSaving = false,
                                              );
                                              if (ctx.mounted) {
                                                ScaffoldMessenger.of(
                                                  ctx,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(e.toString()),
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                    child: isSaving
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Color(0xFF061C19),
                                            ),
                                          )
                                        : Text(
                                            queuedTitles.length > 1
                                                ? 'Assign ${queuedTitles.length} Tasks'
                                                : queuedTitles.length == 1
                                                ? 'Assign Tasks'
                                                : 'Add Task',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Expanded(
                        child: tasks.isEmpty
                            ? const Center(
                                child: Text(
                                  'No group tasks yet. Assigned tasks show up automatically in each member’s activities and FinishX Coach will follow up.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: FinishXColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollCtrl,
                                itemCount: tasks.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                                itemBuilder: (_, index) {
                                  final GroupTask t = tasks[index];
                                  final subtitleParts = <String>[
                                    t.assignedToFirstName != null
                                        ? 'Assigned to ${t.isAssignedToMe ? 'You' : t.assignedToFirstName}'
                                        : 'Anyone',
                                    if (t.dueDate != null)
                                      'Due ${DateTimeUtils.formatShortDate(t.dueDate!)}',
                                  ];
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: Icon(
                                        t.isCompleted
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                  .radio_button_unchecked_rounded,
                                        color: t.isCompleted
                                            ? FinishXColors.kineticMint
                                            : FinishXColors.textSecondary,
                                      ),
                                      onPressed: () {
                                        ref
                                            .read(
                                              groupControllerProvider.notifier,
                                            )
                                            .toggleTaskStatus(
                                              groupId: group.id,
                                              taskId: t.id,
                                              completed: !t.isCompleted,
                                            );
                                      },
                                    ),
                                    title: Text(
                                      t.title,
                                      style: TextStyle(
                                        color: t.isCompleted
                                            ? FinishXColors.textMuted
                                            : Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        decoration: t.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      subtitleParts.join(' · '),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF9BB6AE),
                                      ),
                                    ),
                                    trailing: t.createdById == currentUserId
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 18,
                                              color: FinishXColors.textMuted,
                                            ),
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    groupControllerProvider
                                                        .notifier,
                                                  )
                                                  .deleteTask(
                                                    groupId: group.id,
                                                    taskId: t.id,
                                                  );
                                            },
                                          )
                                        : null,
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openCreatePublicGroupSheet() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final membersCtrl = TextEditingController();
    JourneyCategory? selectedCategory;
    bool isPublic = true;
    bool isCreating = false;

    final created = await showModalBottomSheet<AccountabilityGroup>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A201C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: FinishXColors.cardBorder,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Create Group',
                    style: TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Public / Private visibility selector
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: FinishXColors.cardSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: FinishXColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => isPublic = true),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: isPublic
                                    ? FinishXColors.kineticMint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.public_rounded,
                                    size: 16,
                                    color: isPublic
                                        ? const Color(0xFF061C19)
                                        : FinishXColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Public',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: isPublic
                                          ? const Color(0xFF061C19)
                                          : FinishXColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => isPublic = false),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: !isPublic
                                    ? FinishXColors.kineticMint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 16,
                                    color: !isPublic
                                        ? const Color(0xFF061C19)
                                        : FinishXColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Private',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: !isPublic
                                          ? const Color(0xFF061C19)
                                          : FinishXColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPublic
                        ? 'Anyone can discover and join this group.'
                        : 'Only people you add can see and join this group.',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: FinishXColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: Colors.white, fontSize: 14.5),
                    decoration: InputDecoration(
                      labelText: 'Group name',
                      hintText: 'e.g. 5AM Study Club, Python Builders...',
                      filled: true,
                      fillColor: FinishXColors.cardSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Short description (optional)',
                      hintText: 'What is this group finishing together?',
                      filled: true,
                      fillColor: FinishXColors.cardSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: membersCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Add members (optional)',
                      hintText: 'Emails or usernames, separated by commas',
                      filled: true,
                      fillColor: FinishXColors.cardSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('Auto Category'),
                            selected: selectedCategory == null,
                            onSelected: (_) =>
                                setSheetState(() => selectedCategory = null),
                          ),
                        ),
                        ...JourneyCategory.values.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat.label),
                              selected: selectedCategory == cat,
                              onSelected: (_) =>
                                  setSheetState(() => selectedCategory = cat),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FinishXPrimaryButton(
                    label: isPublic
                        ? 'Create Public Group'
                        : 'Create Private Group',
                    useMintFill: true,
                    isLoading: isCreating,
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      if (name.length < 2 || isCreating) return;
                      setSheetState(() => isCreating = true);
                      try {
                        final invites = membersCtrl.text
                            .split(',')
                            .map((s) => s.trim())
                            .where((s) => s.length >= 2)
                            .toList();
                        final group = await ref
                            .read(groupControllerProvider.notifier)
                            .createPublicGroup(
                              name: name,
                              description: descCtrl.text.trim().isEmpty
                                  ? null
                                  : descCtrl.text.trim(),
                              category: selectedCategory,
                              isPublic: isPublic,
                              memberIdentifiers: invites.isEmpty
                                  ? null
                                  : invites,
                              user: user,
                              now: ref.read(clockProvider)(),
                            );
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop(group);
                        }
                      } catch (e) {
                        setSheetState(() => isCreating = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (created != null && mounted) {
      setState(() => _spaceIndex = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created.isPublic
                ? '${created.name} is now live & public'
                : '${created.name} created (Private)',
          ),
        ),
      );
      // Pull FinishX Coach's welcome / goal question right into chat
      _coachFollowUpTimer?.cancel();
      _coachFollowUpTimer = Timer(const Duration(seconds: 4), () {
        if (!mounted || _spaceIndex != 0) return;
        ref.read(groupControllerProvider.notifier).refreshMyGroup();
      });
    }
  }

  Future<void> _openGroupPreviewSheet(AccountabilityGroup summary) async {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A201C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _GroupPreviewSheet(
        summary: summary,
        fetchDetails: () => ref
            .read(groupControllerProvider.notifier)
            .fetchGroupDetails(summary.id),
        onJoin: () async {
          Navigator.of(ctx).pop();
          await _joinGroup(summary);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupState = ref.watch(groupControllerProvider);
    final coursesState = ref.watch(coursesControllerProvider);
    final openJourney = ref.watch(journeyWorkspaceProvider).openJourney;
    final now = ref.watch(clockProvider)();
    final group = groupState.group;

    // Auto-scroll when a new message (e.g. from FinishX Coach or a teammate) arrives
    if (groupState.messages.length > _lastMessageCount) {
      final hadPrevious = _lastMessageCount > 0;
      _lastMessageCount = groupState.messages.length;
      if (hadPrevious && _spaceIndex == 0) {
        _scrollToBottom();
      }
    } else if (groupState.messages.length != _lastMessageCount) {
      _lastMessageCount = groupState.messages.length;
    }

    // Private optional question meant ONLY for this user to answer straight into chat
    final personalQuestion = coursesState
        .activeDiscussionPromptFor(openJourney)
        ?.week
        .discussionPrompt;

    return Scaffold(
      backgroundColor: const Color(0xFF061C19),
      body: FinishXAmbientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // WhatsApp-style Group Header
              ResponsiveContainer(
                padding: const EdgeInsets.fromLTRB(
                  FinishXSpacing.lg,
                  FinishXSpacing.md,
                  FinishXSpacing.lg,
                  FinishXSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: (_spaceIndex == 0 && group != null)
                            ? () => _openGroupInfoSheet(group)
                            : null,
                        child: Row(
                          children: [
                            if (_spaceIndex == 0 && group != null) ...[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: FinishXColors.kineticMint.withValues(
                                    alpha: 0.16,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: FinishXColors.kineticMint.withValues(
                                      alpha: 0.45,
                                    ),
                                  ),
                                ),
                                child: Icon(
                                  group.category.icon,
                                  color: FinishXColors.kineticMint,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 11),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _spaceIndex == 0
                                        ? (group?.name ?? 'Groups')
                                        : 'Explore Groups',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: FinishXTypography.headingFont,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 19,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (_spaceIndex == 0 && group != null)
                                    Text(
                                      '${group.memberCount} ${group.memberCount == 1 ? 'member' : 'members'} · Tap for info',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                    ),
                    if (_spaceIndex == 1)
                      InkWell(
                        onTap: _openCreatePublicGroupSheet,
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: FinishXColors.kineticMint,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 15,
                                color: Color(0xFF061C19),
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Create',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF061C19),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(width: 2),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        if (_spaceIndex == 0) {
                          ref
                              .read(groupControllerProvider.notifier)
                              .refreshMyGroup();
                        } else {
                          ref
                              .read(groupControllerProvider.notifier)
                              .loadDiscoverGroups(
                                category: _discoverCategory,
                                search: _searchCtrl.text,
                              );
                        }
                      },
                    ),
                  ],
                ),
              ),

              // Top Switcher: [ My Group ] | [ Explore Groups ]
              ResponsiveContainer(
                padding: const EdgeInsets.fromLTRB(
                  FinishXSpacing.lg,
                  2,
                  FinishXSpacing.lg,
                  FinishXSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: FinishXColors.cardSurface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: FinishXColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      _GroupTabPill(
                        label: 'My Group',
                        isSelected: _spaceIndex == 0,
                        onTap: () => setState(() => _spaceIndex = 0),
                      ),
                      _GroupTabPill(
                        label: 'Explore Groups',
                        isSelected: _spaceIndex == 1,
                        onTap: () {
                          setState(() => _spaceIndex = 1);
                          ref
                              .read(groupControllerProvider.notifier)
                              .loadDiscoverGroups(
                                category: _discoverCategory,
                                search: _searchCtrl.text,
                              );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Body
              Expanded(
                child: _spaceIndex == 0
                    ? _buildWhatsAppChatView(
                        context,
                        groupState,
                        group,
                        personalQuestion,
                        now,
                      )
                    : _buildExploreGroupsView(context, groupState, now),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWhatsAppChatView(
    BuildContext context,
    GroupCommunityState groupState,
    AccountabilityGroup? group,
    String? personalQuestion,
    DateTime now,
  ) {
    if (group == null) {
      return Center(
        child: ResponsiveContainer(
          child: FinishXEmptyState(
            icon: Icons.groups_2_outlined,
            title: 'No group yet',
            description: 'Join an active group or create your own.',
            actionLabel: 'Explore Groups',
            onAction: () {
              setState(() => _spaceIndex = 1);
              ref.read(groupControllerProvider.notifier).loadDiscoverGroups();
            },
          ),
        ),
      );
    }

    // Merge real chat messages + subtle inline system events chronologically
    final timeline = <_ChatTimelineEntry>[
      ...groupState.messages.map(_ChatTimelineEntry.message),
      ...groupState.feed.map(_ChatTimelineEntry.event),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return Column(
      children: [
        // Live Scrollable WhatsApp Chat Stream
        Expanded(
          child: RefreshIndicator(
            color: FinishXColors.kineticMint,
            backgroundColor: FinishXColors.cardSurface,
            onRefresh: () =>
                ref.read(groupControllerProvider.notifier).refreshMyGroup(),
            child: timeline.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 48,
                    ),
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C2520),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: FinishXColors.kineticMint.withValues(
                                alpha: 0.18,
                              ),
                            ),
                          ),
                          child: Text(
                            'Welcome to ${group.name}. Send a message below to kick off the conversation.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFFA8C1B8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    controller: _chatScrollCtrl,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: timeline.length,
                    itemBuilder: (context, index) {
                      final entry = timeline[index];
                      if (entry.message != null) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _WhatsAppChatBubble(
                            message: entry.message!,
                            now: now,
                          ),
                        );
                      }
                      final activity = entry.activity!;
                      if (_isCelebrationMilestone(activity)) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: _AchievementCelebrationCard(
                            activity: activity,
                            now: now,
                            onPrefillCongratulate: (prefilledText) {
                              _messageCtrl.text = prefilledText;
                              _messageCtrl.selection =
                                  TextSelection.collapsed(
                                    offset: prefilledText.length,
                                  );
                              _messageFocus.requestFocus();
                            },
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: _WhatsAppSystemEventPill(
                          activity: activity,
                          now: now,
                        ),
                      );
                    },
                  ),
          ),
        ),

        // Private 1-line check-in strip ONLY for the current user to reply directly into chat
        if (!_dismissedQuickCheckIn &&
            personalQuestion != null &&
            personalQuestion.trim().isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0E2B25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: FinishXColors.kineticMint.withValues(alpha: 0.28),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.reply_rounded,
                  size: 16,
                  color: FinishXColors.kineticMint,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _messageFocus.requestFocus();
                    },
                    child: Text(
                      personalQuestion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _dismissedQuickCheckIn = true),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: FinishXColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // WhatsApp-style Bottom Message Composer
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 96),
          decoration: const BoxDecoration(
            color: Color(0xFF071D19),
            border: Border(top: BorderSide(color: FinishXColors.cardBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageCtrl,
                  focusNode: _messageFocus,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 1,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white, fontSize: 14.5),
                  onSubmitted: (_) => _sendMessage(group),
                  decoration: InputDecoration(
                    hintText: 'Message ${group.name}...',
                    hintStyle: const TextStyle(
                      color: FinishXColors.textMuted,
                      fontSize: 14,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF0F2A24),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: FinishXColors.cardBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: FinishXColors.cardBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(
                        color: FinishXColors.kineticMint.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: FinishXColors.kineticMint,
                shape: const CircleBorder(),
                child: IconButton(
                  icon: _isSendingMessage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: FinishXColors.darkBg,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          size: 19,
                          color: FinishXColors.darkBg,
                        ),
                  onPressed: _isSendingMessage
                      ? null
                      : () {
                          if (!_dismissedQuickCheckIn &&
                              personalQuestion != null &&
                              _messageCtrl.text.trim().isNotEmpty) {
                            setState(() => _dismissedQuickCheckIn = true);
                          }
                          _sendMessage(group);
                        },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExploreGroupsView(
    BuildContext context,
    GroupCommunityState groupState,
    DateTime now,
  ) {
    final groups = groupState.discoveredGroups;

    return RefreshIndicator(
      color: FinishXColors.kineticMint,
      backgroundColor: FinishXColors.cardSurface,
      onRefresh: () => ref
          .read(groupControllerProvider.notifier)
          .loadDiscoverGroups(
            category: _discoverCategory,
            search: _searchCtrl.text,
          ),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 112),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                onChanged: (value) {
                  ref
                      .read(groupControllerProvider.notifier)
                      .loadDiscoverGroups(
                        category: _discoverCategory,
                        search: value,
                      );
                },
                decoration: InputDecoration(
                  hintText: 'Search active groups...',
                  hintStyle: const TextStyle(color: FinishXColors.textMuted),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: FinishXColors.textSecondary,
                    size: 20,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: FinishXColors.cardSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: FinishXColors.cardBorder,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _discoverCategory == null,
                        onSelected: (_) {
                          setState(() => _discoverCategory = null);
                          ref
                              .read(groupControllerProvider.notifier)
                              .loadDiscoverGroups(search: _searchCtrl.text);
                        },
                      ),
                    ),
                    ...JourneyCategory.values.map((cat) {
                      final selected = _discoverCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat.label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _discoverCategory = cat);
                            ref
                                .read(groupControllerProvider.notifier)
                                .loadDiscoverGroups(
                                  category: cat,
                                  search: _searchCtrl.text,
                                );
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: FinishXSpacing.md),
              if (groupState.isDiscoverLoading && groups.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: FinishXColors.kineticMint,
                    ),
                  ),
                )
              else if (groups.isEmpty)
                const FinishXEmptyState(
                  icon: Icons.public_rounded,
                  title: 'No active groups found',
                  description:
                      'Create a public group or start a journey to open one.',
                )
              else
                ...groups.map((item) {
                  final isJoining = _joiningGroupId == item.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _DiscoverGroupCard(
                      group: item,
                      now: now,
                      isJoining: isJoining,
                      onPreview: () => _openGroupPreviewSheet(item),
                      onJoin: item.isMember
                          ? () => setState(() => _spaceIndex = 0)
                          : () => _joinGroup(item),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _WhatsAppChatBubble extends StatelessWidget {
  const _WhatsAppChatBubble({required this.message, required this.now});

  final GroupMessage message;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isCurrentUser;
    final h = message.createdAt.hour;
    final m = message.createdAt.minute.toString().padLeft(2, '0');
    final suffix = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final timeStr = '$h12:$m $suffix';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isMe) ...[
          message.isAi
              ? const _CoachAvatar(radius: 15)
              : FinishXUserAvatar(
                  initials: message.senderInitials,
                  avatarUrl: message.senderAvatarUrl,
                  radius: 15,
                ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 290),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 7),
            decoration: BoxDecoration(
              color: isMe
                  ? const Color(0xFF14473B)
                  : message.isAi
                      ? const Color(0xFF0D2A24)
                      : const Color(0xFF0E2621),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              border: Border.all(
                color: isMe
                    ? FinishXColors.kineticMint.withValues(alpha: 0.35)
                    : message.isAi
                        ? FinishXColors.kineticMint.withValues(alpha: 0.22)
                        : FinishXColors.cardBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMe) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          message.isAi
                              ? message.senderName
                              : message.senderFirstName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: FinishXColors.kineticMint,
                          ),
                        ),
                      ),
                      if (message.isAi) ...[
                        const SizedBox(width: 5),
                        const _SubtleAiBadge(),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message.content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      timeStr,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF9BB6AE),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.done_all_rounded,
                        size: 13,
                        color: FinishXColors.kineticMint,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

bool _isCelebrationMilestone(FeedActivity activity) {
  if (activity.type == FeedActivityType.sessionCompleted ||
      activity.type == FeedActivityType.weeklyCommitmentCompleted ||
      activity.type == FeedActivityType.consistencyStreak ||
      activity.type == FeedActivityType.journeyCompleted) {
    return true;
  }
  if (activity.detailText != null && activity.detailText!.trim().isNotEmpty) {
    return true;
  }
  final lower = activity.message.toLowerCase();
  final isRoutineSystemNotice =
      lower.contains(' joined ') ||
      lower.contains(' added ') ||
      lower.contains(' left ') ||
      lower.contains(' created ') ||
      lower.contains(' started tracking ');
  return !isRoutineSystemNotice;
}

class _AchievementCelebrationCard extends StatelessWidget {
  const _AchievementCelebrationCard({
    required this.activity,
    required this.now,
    required this.onPrefillCongratulate,
  });

  final FeedActivity activity;
  final DateTime now;
  final ValueChanged<String> onPrefillCongratulate;

  String get _actorFirstName {
    final name = activity.actorName.trim();
    if (name.isEmpty) return 'there';
    return name.split(RegExp(r'\s+')).first;
  }

  ({String label, IconData icon}) get _badgeMeta {
    switch (activity.type) {
      case FeedActivityType.sessionCompleted:
        return (
          label: 'SESSION COMPLETED',
          icon: Icons.check_circle_rounded,
        );
      case FeedActivityType.weeklyCommitmentCompleted:
        return (
          label: 'WEEKLY GOAL HIT',
          icon: Icons.workspace_premium_rounded,
        );
      case FeedActivityType.consistencyStreak:
        return (
          label: 'CONSISTENCY STREAK',
          icon: Icons.local_fire_department_rounded,
        );
      case FeedActivityType.journeyCompleted:
        return (
          label: 'JOURNEY COMPLETE',
          icon: Icons.verified_rounded,
        );
      case FeedActivityType.progressShared:
        return (
          label: 'JOURNEY UPDATE',
          icon: Icons.auto_awesome_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _badgeMeta;
    final firstName = _actorFirstName;
    final detail = activity.detailText?.trim();
    final isOwn = activity.isCurrentUser;

    final quickCheers = <(String label, String message)>[
      ('👏 Congrats!', 'Congrats $firstName! Well done 👏'),
      ('🔥 Keep going!', 'Keep going $firstName! Amazing momentum 🔥'),
      ('💪 Way to go!', 'Way to go $firstName! Stay locked in 💪'),
      ('🎉 Big win!', 'Huge win $firstName! Celebrate this one 🎉'),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E2F28), Color(0xFF09211C)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: FinishXColors.kineticMint.withValues(alpha: 0.34),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: FinishXColors.kineticMint.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Achievement Badge Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: FinishXColors.kineticMint.withValues(alpha: 0.38),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      meta.icon,
                      size: 13,
                      color: FinishXColors.kineticMint,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      meta.label,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: FinishXColors.kineticMint,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                DateTimeUtils.formatRelativeDateTime(activity.createdAt, now),
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9BB6AE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Headline + Actor Avatar
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinishXUserAvatar(
                initials: activity.actorInitials,
                radius: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  activity.message,
                  style: const TextStyle(
                    fontFamily: FinishXTypography.headingFont,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          // Highlighted Update Quote (when detailText is present)
          if (detail != null && detail.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF071B17),
                borderRadius: BorderRadius.circular(11),
                border: const Border(
                  left: BorderSide(
                    color: FinishXColors.kineticMint,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                '“$detail”',
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFFEAF7F1),
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 11),
          // Celebration Prompt
          Text(
            isOwn
                ? 'Milestone celebrated with the group — tap to share a note:'
                : 'Congratulate $firstName — tap to prefill & send:',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA8C1B8),
            ),
          ),
          const SizedBox(height: 8),
          // One-tap Quick Congratulate Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quickCheers.map((cheer) {
                return Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: InkWell(
                    onTap: () => onPrefillCongratulate(cheer.$2),
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: FinishXColors.kineticMint.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: FinishXColors.kineticMint.withValues(
                            alpha: 0.32,
                          ),
                        ),
                      ),
                      child: Text(
                        cheer.$1,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: FinishXColors.kineticMint,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhatsAppSystemEventPill extends StatelessWidget {
  const _WhatsAppSystemEventPill({required this.activity, required this.now});

  final FeedActivity activity;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF0A201C),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: FinishXColors.kineticMint.withValues(alpha: 0.14),
          ),
        ),
        child: Text(
          '${activity.message} · ${DateTimeUtils.formatRelativeDateTime(activity.createdAt, now)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF9BB6AE),
            height: 1.3,
          ),
        ),
      ),
    );
  }
}

class _DiscoverGroupCard extends StatelessWidget {
  const _DiscoverGroupCard({
    required this.group,
    required this.now,
    required this.isJoining,
    required this.onPreview,
    required this.onJoin,
  });

  final AccountabilityGroup group;
  final DateTime now;
  final bool isJoining;
  final VoidCallback onPreview;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final latestMsg = group.recentMessages.isNotEmpty
        ? group.recentMessages.last
        : null;
    final latestActivity = group.recentFeed.isNotEmpty
        ? group.recentFeed.first
        : null;

    return FinishXCard(
      onTap: onPreview,
      padding: const EdgeInsets.all(FinishXSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  group.category.icon,
                  color: FinishXColors.kineticMint,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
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
                      '${group.category.label} · ${group.memberCount} ${group.memberCount == 1 ? 'member' : 'members'} · ${group.messageCount} messages',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: FinishXColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (group.isMember)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: FinishXColors.kineticMint.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'Joined',
                    style: TextStyle(
                      color: FinishXColors.kineticMint,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (latestMsg != null || latestActivity != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: FinishXColors.cardSurfaceLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                latestMsg != null
                    ? '${latestMsg.senderFirstName}: ${latestMsg.content}'
                    : '${latestActivity!.message} · ${DateTimeUtils.formatRelativeDateTime(latestActivity.createdAt, now)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, color: Colors.white70),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinishXSecondaryButton(
                  label: 'Preview Chat',
                  compact: true,
                  onPressed: onPreview,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FinishXPrimaryButton(
                  label: group.isMember ? 'Open Chat' : 'Join Group',
                  compact: true,
                  useMintFill: !group.isMember,
                  isLoading: isJoining,
                  onPressed: onJoin,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupPreviewSheet extends StatefulWidget {
  const _GroupPreviewSheet({
    required this.summary,
    required this.fetchDetails,
    required this.onJoin,
  });

  final AccountabilityGroup summary;
  final Future<GroupDetailsBundle> Function() fetchDetails;
  final VoidCallback onJoin;

  @override
  State<_GroupPreviewSheet> createState() => _GroupPreviewSheetState();
}

class _GroupPreviewSheetState extends State<_GroupPreviewSheet> {
  GroupDetailsBundle? _details;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await widget.fetchDetails();
      if (mounted) {
        setState(() {
          _details = res;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final group = _details?.group ?? widget.summary;
    final messages = _details?.messages ?? widget.summary.recentMessages;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, scrollCtrl) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FinishXColors.cardBorder,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                group.name,
                style: const TextStyle(
                  fontFamily: FinishXTypography.headingFont,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${group.category.label} · ${group.memberCount} ${group.memberCount == 1 ? 'member' : 'members'}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: FinishXColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: FinishXColors.kineticMint,
                        ),
                      )
                    : messages.isEmpty
                    ? const Center(
                        child: Text(
                          'No messages yet. Join and start the chat.',
                          style: TextStyle(color: FinishXColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollCtrl,
                        itemCount: messages.length,
                        itemBuilder: (_, idx) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _WhatsAppChatBubble(
                            message: messages[idx],
                            now: now,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              FinishXPrimaryButton(
                label: group.isMember ? 'Open Chat' : 'Join Group',
                useMintFill: true,
                onPressed: widget.onJoin,
              ),
            ],
          ),
        );
      },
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
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? FinishXColors.kineticMint : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

class _SubtleAiBadge extends StatelessWidget {
  const _SubtleAiBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 1.5),
      decoration: BoxDecoration(
        color: FinishXColors.kineticMint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: FinishXColors.kineticMint.withValues(alpha: 0.30),
          width: 0.75,
        ),
      ),
      child: const Text(
        'AI',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: Color(0xFF9DF0CD),
          height: 1.15,
        ),
      ),
    );
  }
}

class _CoachAvatar extends StatelessWidget {
  const _CoachAvatar({this.radius = 15});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      padding: EdgeInsets.all(radius * 0.28),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF09221C),
        border: Border.all(
          color: FinishXColors.kineticMint.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Image.asset(
        'assets/images/finishx_logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
