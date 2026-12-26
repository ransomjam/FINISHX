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
import '../../data/repositories/group_repository.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/accountability_group.dart';
import '../../domain/models/feed_activity.dart';
import '../../domain/models/finishx_course.dart';
import '../../domain/models/group_message.dart';

class AccountabilityGroupScreen extends ConsumerStatefulWidget {
  const AccountabilityGroupScreen({super.key});

  @override
  ConsumerState<AccountabilityGroupScreen> createState() =>
      _AccountabilityGroupScreenState();
}

class _AccountabilityGroupScreenState
    extends ConsumerState<AccountabilityGroupScreen> {
  int _spaceIndex = 0; // 0: My Group, 1: Explore Groups
  int _myGroupTabIndex = 0; // 0: Chat, 1: Activity, 2: Members
  final _messageCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  JourneyCategory? _discoverCategory;
  bool _isSendingMessage = false;
  String? _joiningGroupId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(groupControllerProvider.notifier).refreshMyGroup();
      ref.read(groupControllerProvider.notifier).loadDiscoverGroups();
    });
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(AccountabilityGroup group) async {
    final text = _messageCtrl.text.trim();
    final user = ref.read(authControllerProvider).user;
    if (text.isEmpty || user == null || _isSendingMessage) return;

    setState(() => _isSendingMessage = true);
    _messageCtrl.clear();
    try {
      await ref
          .read(groupControllerProvider.notifier)
          .sendMessage(
            groupId: group.id,
            content: text,
            user: user,
            now: ref.read(clockProvider)(),
          );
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
      setState(() {
        _spaceIndex = 0;
        _myGroupTabIndex = 0;
      });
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

  Future<void> _openCreatePublicGroupSheet() async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;

    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    JourneyCategory? selectedCategory;
    bool isCreating = false;

    final created = await showModalBottomSheet<AccountabilityGroup>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0A201C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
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
                    'Create Public Group',
                    style: TextStyle(
                      fontFamily: FinishXTypography.headingFont,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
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
                    label: 'Create Public Group',
                    useMintFill: true,
                    isLoading: isCreating,
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      if (name.length < 2 || isCreating) return;
                      setSheetState(() => isCreating = true);
                      try {
                        final group = await ref
                            .read(groupControllerProvider.notifier)
                            .createPublicGroup(
                              name: name,
                              description: descCtrl.text.trim().isEmpty
                                  ? null
                                  : descCtrl.text.trim(),
                              category: selectedCategory,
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
      setState(() {
        _spaceIndex = 0;
        _myGroupTabIndex = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${created.name} is now live & public')),
      );
    }
  }

  Future<void> _openGroupPreviewSheet(AccountabilityGroup summary) async {
    showModalBottomSheet<void>(
      context: context,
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
                'WEEKLY PROMPT',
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
                  hintText: 'Share your takeaway...',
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
                label: 'Share with Group',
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
    final openJourney = ref.watch(journeyWorkspaceProvider).openJourney;
    final now = ref.watch(clockProvider)();
    final group = groupState.group;

    final promptCtx = coursesState.activeDiscussionPromptFor(openJourney);

    return Scaffold(
      backgroundColor: FinishXColors.darkBg,
      appBar: AppBar(
        backgroundColor: FinishXColors.darkBg,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _spaceIndex == 0
                  ? (group?.name ?? 'Groups')
                  : 'Explore Active Groups',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: Colors.white,
              ),
            ),
            if (_spaceIndex == 0 && group != null)
              Text(
                '${group.category.label} · ${group.memberCount} ${group.memberCount == 1 ? 'member' : 'members'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: FinishXColors.textSecondary,
                ),
              ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _openCreatePublicGroupSheet,
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              size: 18,
              color: FinishXColors.kineticMint,
            ),
            label: const Text(
              'Create',
              style: TextStyle(
                color: FinishXColors.kineticMint,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: () {
              if (_spaceIndex == 0) {
                ref.read(groupControllerProvider.notifier).refreshMyGroup();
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
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Switcher: [ My Group ] | [ Explore Groups ]
            ResponsiveContainer(
              padding: const EdgeInsets.fromLTRB(
                FinishXSpacing.lg,
                4,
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
                  ? _buildMyGroupView(context, groupState, group, promptCtx, now)
                  : _buildExploreGroupsView(context, groupState, now),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyGroupView(
    BuildContext context,
    GroupCommunityState groupState,
    AccountabilityGroup? group,
    ActiveCourseDiscussionContext? promptCtx,
    DateTime now,
  ) {
    if (group == null) {
      return Center(
        child: ResponsiveContainer(
          child: FinishXEmptyState(
            icon: Icons.groups_2_outlined,
            title: 'No active group yet',
            description:
                'Start a journey or browse active groups to join.',
            actionLabel: 'Explore Groups',
            onAction: () {
              setState(() => _spaceIndex = 1);
              ref.read(groupControllerProvider.notifier).loadDiscoverGroups();
            },
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: FinishXColors.kineticMint,
            backgroundColor: FinishXColors.cardSurface,
            onRefresh: () =>
                ref.read(groupControllerProvider.notifier).refreshMyGroup(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 112),
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Compact group stats bar
                    FinishXCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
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
                            height: 32,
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
                            height: 32,
                            color: FinishXColors.cardBorder,
                          ),
                          Expanded(
                            child: _GroupMetricColumn(
                              icon: Icons.insights_rounded,
                              value: '${group.sampleHealthScore}%',
                              label: 'Health',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: FinishXSpacing.sm),

                    // Sub-tabs: [ Chat ] [ Activity ] [ Members ]
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: FinishXColors.cardSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: FinishXColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          _GroupTabPill(
                            label: 'Chat (${groupState.messages.length})',
                            isSelected: _myGroupTabIndex == 0,
                            onTap: () => setState(() => _myGroupTabIndex = 0),
                          ),
                          _GroupTabPill(
                            label: 'Activity',
                            isSelected: _myGroupTabIndex == 1,
                            onTap: () => setState(() => _myGroupTabIndex = 1),
                          ),
                          _GroupTabPill(
                            label: 'Members',
                            isSelected: _myGroupTabIndex == 2,
                            onTap: () => setState(() => _myGroupTabIndex = 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: FinishXSpacing.md),

                    if (_myGroupTabIndex == 0) ...[
                      if (groupState.messages.isEmpty)
                        FinishXCard(
                          padding: const EdgeInsets.all(FinishXSpacing.lg),
                          child: Column(
                            children: const [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 32,
                                color: FinishXColors.kineticMint,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Say hello to your group',
                                style: TextStyle(
                                  fontFamily: FinishXTypography.headingFont,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Share your goal or check in below. Members who join will see it here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: FinishXColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...groupState.messages.map(
                          (msg) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _GroupChatBubble(message: msg, now: now),
                          ),
                        ),
                    ] else if (_myGroupTabIndex == 1) ...[
                      if (promptCtx != null) ...[
                        _AutoGroupDiscussionPromptCard(
                          contextData: promptCtx,
                          onShareTakeaway: () => _showGroupPromptReplySheet(
                            context: context,
                            course: promptCtx.course,
                            week: promptCtx.week,
                          ),
                          onOpenCourse: () =>
                              context.push('/courses/${promptCtx.course.id}'),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (groupState.feed.isEmpty)
                        const FinishXEmptyState(
                          icon: Icons.bolt_rounded,
                          title: 'No activity yet',
                          description:
                              'Completed sessions and updates from group members appear here.',
                        )
                      else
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
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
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
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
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
        ),

        // Live Chat Input Bar when on Chat tab
        if (_myGroupTabIndex == 0)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 98),
            decoration: const BoxDecoration(
              color: Color(0xFF0A1F1B),
              border: Border(
                top: BorderSide(color: FinishXColors.cardBorder),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    onSubmitted: (_) => _sendMessage(group),
                    decoration: InputDecoration(
                      hintText: 'Message ${group.name}...',
                      hintStyle: const TextStyle(
                        color: FinishXColors.textMuted,
                        fontSize: 13.5,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      filled: true,
                      fillColor: FinishXColors.cardSurface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(99),
                        borderSide: const BorderSide(
                          color: FinishXColors.cardBorder,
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
                        : () => _sendMessage(group),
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
              // Search active groups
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

              // Category filter pills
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
                      'Try another category or start a journey to open a new group.',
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
                      '${group.category.label} · ${group.memberCount} ${group.memberCount == 1 ? 'member' : 'members'} · ${group.messageCount} chats',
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

          // Live activity or chat preview so users can follow along before joining
          if (latestMsg != null || latestActivity != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: FinishXColors.cardSurfaceLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (latestMsg != null) ...[
                    Text(
                      '${latestMsg.senderFirstName}: "${latestMsg.content}"',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  if (latestActivity != null)
                    Text(
                      '${latestActivity.message} · ${DateTimeUtils.formatRelativeDateTime(latestActivity.createdAt, now)}',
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

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FinishXSecondaryButton(
                  label: 'View Activity & Chat',
                  compact: true,
                  onPressed: onPreview,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FinishXPrimaryButton(
                  label: group.isMember ? 'Open Group' : 'Join Group',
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
  int _tab = 0; // 0: Chat, 1: Activity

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
    final feed = _details?.feed ?? widget.summary.recentFeed;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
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
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: FinishXColors.cardSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _GroupTabPill(
                      label: 'Chat (${messages.length})',
                      isSelected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _GroupTabPill(
                      label: 'Activity (${feed.length})',
                      isSelected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: FinishXColors.kineticMint,
                        ),
                      )
                    : ListView(
                        controller: scrollCtrl,
                        children: [
                          if (_tab == 0) ...[
                            if (messages.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'No chat messages yet. Join and start the conversation.',
                                    style: TextStyle(
                                      color: FinishXColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...messages.map(
                                (m) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _GroupChatBubble(message: m, now: now),
                                ),
                              ),
                          ] else ...[
                            if (feed.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'No member activity yet.',
                                    style: TextStyle(
                                      color: FinishXColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...feed.map(
                                (a) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _FeedActivityCard(
                                    activity: a,
                                    now: now,
                                    onToggleReaction: (_) {},
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              FinishXPrimaryButton(
                label: group.isMember ? 'Open Group' : 'Join & Follow Along',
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

class _GroupChatBubble extends StatelessWidget {
  const _GroupChatBubble({required this.message, required this.now});

  final GroupMessage message;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final isMe = message.isCurrentUser;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isMe) ...[
          CircleAvatar(
            radius: 15,
            backgroundColor: FinishXColors.cardSurfaceLight,
            child: Text(
              message.senderInitials,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: FinishXColors.kineticMint,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: isMe
                  ? FinishXColors.kineticMint.withValues(alpha: 0.18)
                  : FinishXColors.cardSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isMe
                    ? FinishXColors.kineticMint.withValues(alpha: 0.4)
                    : FinishXColors.cardBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isMe ? 'You' : message.senderFirstName,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: FinishXColors.kineticMint,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateTimeUtils.formatRelativeDateTime(
                        message.createdAt,
                        now,
                      ),
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: FinishXColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message.content,
                  style: const TextStyle(
                    fontSize: 13.8,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
        Icon(icon, size: 18, color: FinishXColors.kineticMint),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: FinishXColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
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
              fontSize: 12.5,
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
                  'WEEKLY PROMPT',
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
            '${course.title} · ${week.weekLabel}',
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
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          FinishXSecondaryButton(
            label: 'Share Takeaway',
            compact: true,
            icon: Icons.groups_2_outlined,
            onPressed: onShareTakeaway,
          ),
        ],
      ),
    );
  }
}
