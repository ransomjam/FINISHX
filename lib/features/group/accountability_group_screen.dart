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
  String? _replyToSender;
  String? _replyToSnippet;
  final Set<String> _sentPromptActivityIds = <String>{};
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

  void _startReply({required String sender, required String snippet}) {
    setState(() {
      _replyToSender = sender.trim().isEmpty ? 'Member' : sender.trim();
      _replyToSnippet = snippet.trim();
    });
    _messageFocus.requestFocus();
  }

  void _clearReply() {
    if (_replyToSender == null && _replyToSnippet == null) return;
    setState(() {
      _replyToSender = null;
      _replyToSnippet = null;
    });
  }

  Future<void> _sendMessage(
    AccountabilityGroup group, {
    String? overrideText,
    String? replyToSender,
    String? replyToSnippet,
  }) async {
    final rawText = (overrideText ?? _messageCtrl.text).trim();
    final user = ref.read(authControllerProvider).user;
    if (rawText.isEmpty || user == null || _isSendingMessage) return;

    final effectiveReplySender =
        replyToSender ?? (overrideText == null ? _replyToSender : null);
    final effectiveReplySnippet =
        replyToSnippet ?? (overrideText == null ? _replyToSnippet : null);

    final wireContent =
        (effectiveReplySender != null &&
            effectiveReplySender.isNotEmpty &&
            effectiveReplySnippet != null &&
            effectiveReplySnippet.isNotEmpty)
        ? GroupMessage.encodeReply(
            sender: effectiveReplySender,
            snippet: effectiveReplySnippet,
            body: rawText,
          )
        : rawText;

    setState(() {
      _isSendingMessage = true;
      if (overrideText == null) {
        _replyToSender = null;
        _replyToSnippet = null;
      }
    });
    if (overrideText == null) _messageCtrl.clear();
    try {
      await ref
          .read(groupControllerProvider.notifier)
          .sendMessage(
            groupId: group.id,
            content: wireContent,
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
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                    itemCount: timeline.length,
                    itemBuilder: (context, index) {
                      final entry = timeline[index];
                      final showDatePill =
                          index == 0 ||
                          !DateTimeUtils.isSameDay(
                            timeline[index - 1].createdAt,
                            entry.createdAt,
                          );
                      final dateWidget = showDatePill
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: _ChatDatePill(
                                date: entry.createdAt,
                                now: now,
                              ),
                            )
                          : const SizedBox.shrink();

                      if (entry.message != null) {
                        final msg = entry.message!;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            dateWidget,
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _WhatsAppChatBubble(
                                message: msg,
                                now: now,
                                onReply: () => _startReply(
                                  sender: msg.isAi
                                      ? msg.senderName
                                      : msg.senderFirstName,
                                  snippet: msg.displayContent,
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      final activity = entry.activity!;
                      final isJoin = _isJoinActivity(activity);
                      final isCelebration = _isCelebrationMilestone(activity);
                      final detail = activity.detailText?.trim();
                      final actorFirst = _firstNameOf(activity.actorName);
                      // Never ask someone to congratulate or welcome themselves!
                      final showInlinePrompt =
                          !activity.isCurrentUser &&
                          (isJoin || isCelebration) &&
                          !_sentPromptActivityIds.contains(activity.id);

                      final bannerText = activity.isCurrentUser
                          ? activity.message.replaceFirst(
                              RegExp('^${RegExp.escape(actorFirst)}\\b'),
                              'You',
                            )
                          : activity.message;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          dateWidget,
                          if (isCelebration) ...[
                            // Centered Journey Update / Session Banner (matches screenshot)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: _JourneyEventBanner(
                                text: bannerText,
                              ),
                            ),
                            // Actual update text rendered as a taggable chat bubble
                            // (right-aligned outgoing bubble for self, left-aligned for teammates)
                            if (detail != null && detail.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _WhatsAppChatBubble(
                                  message: GroupMessage(
                                    id: 'act_${activity.id}',
                                    groupId: activity.groupId,
                                    userId: activity.id,
                                    senderName: activity.actorName,
                                    senderFirstName: actorFirst,
                                    content: detail,
                                    createdAt: activity.createdAt,
                                    isCurrentUser: activity.isCurrentUser,
                                  ),
                                  now: now,
                                  onReply: () => _startReply(
                                    sender: activity.isCurrentUser
                                        ? 'You'
                                        : actorFirst,
                                    snippet: detail,
                                  ),
                                ),
                              ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: _WhatsAppSystemEventPill(
                                activity: activity,
                                now: now,
                              ),
                            ),
                          if (showInlinePrompt)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 2,
                                bottom: 10,
                              ),
                              child: _InlinePrefilledPromptCard(
                                key: ValueKey('prompt_${activity.id}'),
                                activity: activity,
                                isJoin: isJoin,
                                onSend: (textToSend) async {
                                  setState(
                                    () =>
                                        _sentPromptActivityIds.add(activity.id),
                                  );
                                  await _sendMessage(
                                    group,
                                    overrideText: textToSend,
                                    replyToSender:
                                        (detail != null && detail.isNotEmpty)
                                        ? actorFirst
                                        : null,
                                    replyToSnippet:
                                        (detail != null && detail.isNotEmpty)
                                        ? detail
                                        : null,
                                  );
                                },
                              ),
                            ),
                        ],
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

        // WhatsApp-style Quoted Reply Preview Bar above the composer
        if (_replyToSender != null && _replyToSnippet != null)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
            decoration: BoxDecoration(
              color: const Color(0xFF0B2520),
              borderRadius: BorderRadius.circular(12),
              border: const Border(
                left: BorderSide(
                  color: FinishXColors.kineticMint,
                  width: 3.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _replyToSender!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: FinishXColors.kineticMint,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _replyToSnippet!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: FinishXColors.textSecondary,
                  ),
                  onPressed: _clearReply,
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

String _formatChatClock(DateTime dt) {
  final h = dt.hour;
  final m = dt.minute.toString().padLeft(2, '0');
  final suffix = h >= 12 ? 'PM' : 'AM';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:$m $suffix';
}

String _firstNameOf(String name) {
  final cleaned = name.trim();
  if (cleaned.isEmpty) return 'Member';
  return cleaned.split(RegExp(r'\s+')).first;
}

bool _isJoinActivity(FeedActivity activity) {
  final lower = activity.message.toLowerCase();
  return lower.contains(' joined ') || lower.contains('just joined');
}

class _ChatDatePill extends StatelessWidget {
  const _ChatDatePill({required this.date, required this.now});

  final DateTime date;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final yesterday = now.subtract(const Duration(days: 1));
    final label = DateTimeUtils.isSameDay(date, now)
        ? 'Today'
        : DateTimeUtils.isSameDay(date, yesterday)
        ? 'Yesterday'
        : DateTimeUtils.formatShortDate(date);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF0C231E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFFA8C1B8),
          ),
        ),
      ),
    );
  }
}

class _JourneyEventBanner extends StatelessWidget {
  const _JourneyEventBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 330),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF0B211C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFFD5E6DF),
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _WhatsAppChatBubble extends StatelessWidget {
  const _WhatsAppChatBubble({
    required this.message,
    required this.now,
    this.onReply,
  });

  final GroupMessage message;
  final DateTime now;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isCurrentUser;
    final timeStr = _formatChatClock(message.createdAt);
    final replySender = message.replyToSender;
    final replySnippet = message.replyToContent;
    final bodyText = message.displayContent;

    final bubble = GestureDetector(
      onLongPress: onReply,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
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
              constraints: const BoxConstraints(maxWidth: 295),
              padding: const EdgeInsets.fromLTRB(11, 7, 11, 7),
              decoration: BoxDecoration(
                color: isMe
                    ? const Color(0xFF0F4C36)
                    : message.isAi
                    ? const Color(0xFF0D2A24)
                    : const Color(0xFF122823),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(isMe ? 15 : 4),
                  topRight: Radius.circular(isMe ? 4 : 15),
                  bottomLeft: const Radius.circular(15),
                  bottomRight: const Radius.circular(15),
                ),
                border: Border.all(
                  color: isMe
                      ? FinishXColors.kineticMint.withValues(alpha: 0.25)
                      : message.isAi
                      ? FinishXColors.kineticMint.withValues(alpha: 0.22)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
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
                              fontSize: 12,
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
                  // WhatsApp Quoted Reply Box inside the bubble
                  if (replySender != null && replySnippet != null) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.fromLTRB(9, 5, 9, 5),
                      decoration: BoxDecoration(
                        color: isMe
                            ? const Color(0xFF0A3928)
                            : const Color(0xFF0A1D19),
                        borderRadius: BorderRadius.circular(8),
                        border: const Border(
                          left: BorderSide(
                            color: FinishXColors.kineticMint,
                            width: 3.5,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            replySender,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: FinishXColors.kineticMint,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            replySnippet,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFD0E3DC),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Text(
                    bodyText,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: Colors.white,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Align(
                    alignment: Alignment.bottomRight,
                    widthFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timeStr,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFFA6C4BA),
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.done_all_rounded,
                            size: 13.5,
                            color: FinishXColors.kineticMint,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    // Swipe right to tag & reply (just like WhatsApp)
    if (onReply == null) return bubble;
    return Dismissible(
      key: ValueKey('swipe_${message.id}'),
      direction: DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.18},
      confirmDismiss: (_) async {
        onReply!.call();
        return false;
      },
      background: const Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(left: 12),
          child: Icon(
            Icons.reply_rounded,
            color: FinishXColors.kineticMint,
            size: 20,
          ),
        ),
      ),
      child: bubble,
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

class _InlinePrefilledPromptCard extends StatefulWidget {
  const _InlinePrefilledPromptCard({
    super.key,
    required this.activity,
    required this.isJoin,
    required this.onSend,
  });

  final FeedActivity activity;
  final bool isJoin;
  final Future<void> Function(String text) onSend;

  @override
  State<_InlinePrefilledPromptCard> createState() =>
      _InlinePrefilledPromptCardState();
}

class _InlinePrefilledPromptCardState
    extends State<_InlinePrefilledPromptCard> {
  late final TextEditingController _ctrl;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _defaultPrefilledText());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _extractJourneyTitle(String msg) {
    final quoted = RegExp(r'"([^"]+)"').firstMatch(msg);
    if (quoted != null) return quoted.group(1)!;
    final onMatch = RegExp(
      r'on\s+([^\.]+)\.?$',
      caseSensitive: false,
    ).firstMatch(msg);
    if (onMatch != null) return onMatch.group(1)!.trim();
    return '';
  }

  String _promptHeadline() {
    final first = _firstNameOf(widget.activity.actorName);
    if (widget.isJoin) {
      return '$first just joined the group, welcome them to the group.';
    }
    final journeyTitle = _extractJourneyTitle(widget.activity.message);
    if (widget.activity.type == FeedActivityType.sessionCompleted) {
      return journeyTitle.isNotEmpty
          ? '$first just finished a focus session on $journeyTitle, congratulate them on their progress.'
          : '$first just finished a focus session, congratulate them on their progress.';
    }
    if (widget.activity.type == FeedActivityType.weeklyCommitmentCompleted) {
      return '$first just hit their weekly commitment goal, congratulate them on their consistency.';
    }
    if (widget.activity.type == FeedActivityType.journeyCompleted) {
      return journeyTitle.isNotEmpty
          ? '$first just completed $journeyTitle, celebrate their finish!'
          : '$first just completed their journey, celebrate their finish!';
    }
    return journeyTitle.isNotEmpty
        ? '$first just shared progress on $journeyTitle, congratulate them on their progress.'
        : '$first just shared a journey update, congratulate them on their progress.';
  }

  String _defaultPrefilledText() {
    final first = _firstNameOf(widget.activity.actorName);
    if (widget.isJoin) {
      return 'Welcome to the group, $first! Glad to have you here. 🎉';
    }
    final detail = widget.activity.detailText?.trim();
    if (detail != null && detail.isNotEmpty && detail.length <= 45) {
      return 'Congratulations $first on "$detail"! Keep up the great work! 👏';
    }
    if (widget.activity.type == FeedActivityType.sessionCompleted) {
      return 'Congratulations $first on finishing your session! Keep up the great work! 👏';
    }
    return 'Congratulations $first on your progress! Keep up the great work! 👏';
  }

  Future<void> _handleSend() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await widget.onSend(text);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = _formatChatClock(widget.activity.createdAt);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A201B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFF16A36E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _promptHeadline(),
                  style: const TextStyle(
                    fontFamily: FinishXTypography.headingFont,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.32,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF9BB6AE),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071713),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: TextField(
                    controller: _ctrl,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      height: 1.3,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 6),
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _sending ? null : _handleSend,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: FinishXColors.kineticMint,
                    shape: BoxShape.circle,
                  ),
                  child: _sending
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF061C19),
                          ),
                        )
                      : const Icon(
                          Icons.chevron_right_rounded,
                          size: 24,
                          color: Color(0xFF061C19),
                        ),
                ),
              ),
            ],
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
    final isJoin = _isJoinActivity(activity);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 330),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF0B211C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isJoin
                  ? Icons.person_outline_rounded
                  : Icons.groups_outlined,
              size: 14,
              color: const Color(0xFFA8C1B8),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${activity.message} · ${DateTimeUtils.formatRelativeDateTime(activity.createdAt, now)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFFC2D6CF),
                  height: 1.3,
                ),
              ),
            ),
          ],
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
