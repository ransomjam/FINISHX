import '../../core/utils/id_generator.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/accountability_group.dart';
import '../../domain/models/feed_activity.dart';
import '../../domain/models/feed_reaction.dart';
import '../../domain/models/group_member.dart';
import '../../domain/models/group_message.dart';
import '../../domain/models/group_task.dart';
import '../../domain/models/user.dart';
import '../datasources/finishx_api_client.dart';
import '../datasources/local_storage_datasource.dart';

class GroupDetailsBundle {
  const GroupDetailsBundle({
    required this.group,
    required this.feed,
    required this.messages,
    this.tasks = const [],
  });

  final AccountabilityGroup group;
  final List<FeedActivity> feed;
  final List<GroupMessage> messages;
  final List<GroupTask> tasks;
}

abstract interface class GroupRepository {
  AccountabilityGroup? getAssignedGroup();
  List<FeedActivity> getGroupFeed();
  List<GroupMessage> getGroupMessages();
  List<GroupTask> getGroupTasks();
  List<GroupTask> getMyAssignedTasks();

  Future<GroupDetailsBundle?> refreshMyGroup();
  Future<List<AccountabilityGroup>> fetchMyGroups();
  Future<List<GroupTask>> refreshMyAssignedTasks();
  Future<List<AccountabilityGroup>> discoverGroups({
    JourneyCategory? category,
    String? search,
  });
  Future<GroupDetailsBundle> fetchGroupDetails(String groupId);
  Future<GroupDetailsBundle> joinGroup(String groupId);
  Future<GroupDetailsBundle> addMemberByIdentifier({
    required String groupId,
    required String identifier,
  });
  Future<GroupDetailsBundle> removeMember({
    required String groupId,
    required String memberUserId,
  });
  Future<void> deleteGroup(String groupId);
  Future<GroupDetailsBundle> createPublicGroup({
    required String name,
    String? description,
    JourneyCategory? category,
    bool isPublic = true,
    List<String>? memberIdentifiers,
    required User user,
    required DateTime now,
  });
  Future<List<GroupMessage>> sendMessage({
    required String groupId,
    required String content,
    required User user,
    required DateTime now,
  });
  Future<List<GroupTask>> createTasks({
    required String groupId,
    required List<String> titles,
    String? assignedToUserId,
    String? assignedToIdentifier,
    DateTime? dueDate,
  });
  Future<GroupTask> toggleTaskStatus({
    required String groupId,
    required String taskId,
    required bool completed,
  });
  Future<void> deleteTask({
    required String groupId,
    required String taskId,
  });

  Future<AccountabilityGroup> assignGroupForCategory({
    required JourneyCategory category,
    required User user,
    required DateTime now,
  });
  Future<List<FeedActivity>> recordSystemMilestone({
    required User user,
    required FeedActivityType type,
    required String message,
    String? detailText,
    String? targetGroupId,
    required DateTime now,
  });
  Future<List<FeedActivity>> toggleReaction({
    required String activityId,
    required ReactionType reactionType,
  });
}

/// Real cloud-backed Accountability Group repository using the FinishX Render
/// API (`/api/v1/groups/*`) with clean local cache and ZERO fake/mock members.
class HybridCloudGroupRepository implements GroupRepository {
  HybridCloudGroupRepository({
    required LocalStorageDataSource storage,
    required FinishXApiClient apiClient,
  }) : _storage = storage,
       _api = apiClient;

  final LocalStorageDataSource _storage;
  final FinishXApiClient _api;

  @override
  AccountabilityGroup? getAssignedGroup() {
    final json = _storage.readObject(LocalStorageDataSource.keyGroup);
    if (json == null) return null;
    return AccountabilityGroup.fromJson(json);
  }

  @override
  List<FeedActivity> getGroupFeed() {
    final items =
        _storage
            .readList(LocalStorageDataSource.keyFeed)
            .map(FeedActivity.fromJson)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  @override
  List<GroupMessage> getGroupMessages() {
    final items =
        _storage
            .readList(LocalStorageDataSource.keyGroupMessages)
            .map(GroupMessage.fromJson)
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  @override
  List<GroupTask> getGroupTasks() {
    return _storage
        .readList(LocalStorageDataSource.keyGroupTasks)
        .map(GroupTask.fromJson)
        .toList();
  }

  @override
  List<GroupTask> getMyAssignedTasks() {
    return _storage
        .readList(LocalStorageDataSource.keyMyAssignedTasks)
        .map(GroupTask.fromJson)
        .toList();
  }

  @override
  Future<GroupDetailsBundle?> refreshMyGroup() async {
    if (!_api.hasSessionTokens) {
      final cached = getAssignedGroup();
      if (cached == null) return null;
      return GroupDetailsBundle(
        group: cached,
        feed: getGroupFeed(),
        messages: getGroupMessages(),
        tasks: getGroupTasks(),
      );
    }

    try {
      final res = await _api.get('/groups/my', authenticated: true);
      final data = res['data'];
      if (data == null || data is! Map<String, dynamic>) {
        return null;
      }
      final bundle = _parseGroupBundle(data);
      await _persistActiveBundle(bundle);
      return bundle;
    } catch (_) {
      final cached = getAssignedGroup();
      if (cached == null) return null;
      return GroupDetailsBundle(
        group: cached,
        feed: getGroupFeed(),
        messages: getGroupMessages(),
        tasks: getGroupTasks(),
      );
    }
  }

  @override
  Future<List<AccountabilityGroup>> fetchMyGroups() async {
    if (!_api.hasSessionTokens) {
      final cached = getAssignedGroup();
      return cached != null ? [cached] : const [];
    }
    try {
      final res = await _api.get('/groups/my-groups', authenticated: true);
      final rawList = res['data'] as List<dynamic>? ?? const [];
      final groups = rawList
          .whereType<Map<String, dynamic>>()
          .map(_parseGroupSummary)
          .toList();
      if (groups.isEmpty) {
        final cached = getAssignedGroup();
        if (cached != null) return [cached];
      }
      return groups;
    } catch (_) {
      final cached = getAssignedGroup();
      return cached != null ? [cached] : const [];
    }
  }

  @override
  Future<List<GroupTask>> refreshMyAssignedTasks() async {
    if (!_api.hasSessionTokens) return getMyAssignedTasks();
    try {
      final res = await _api.get('/groups/tasks/my', authenticated: true);
      final rawList = res['data'] as List<dynamic>? ?? const [];
      final tasks = rawList
          .whereType<Map<String, dynamic>>()
          .map(GroupTask.fromJson)
          .toList();
      await _storage.writeList(
        LocalStorageDataSource.keyMyAssignedTasks,
        tasks.map((t) => t.toJson()).toList(),
      );
      return tasks;
    } catch (_) {
      return getMyAssignedTasks();
    }
  }

  @override
  Future<List<AccountabilityGroup>> discoverGroups({
    JourneyCategory? category,
    String? search,
  }) async {
    if (!_api.hasSessionTokens) {
      final cached = getAssignedGroup();
      return cached != null ? [cached] : const [];
    }

    final params = <String, String>{};
    if (category != null) {
      params['category'] = _toApiCategory(category);
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&')}';

    final res = await _api.get('/groups/discover$query', authenticated: true);
    final rawList = res['data'] as List<dynamic>? ?? const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(_parseGroupSummary)
        .toList();
  }

  @override
  Future<GroupDetailsBundle> fetchGroupDetails(String groupId) async {
    final res = await _api.get('/groups/$groupId', authenticated: true);
    final data = res['data'] as Map<String, dynamic>;
    return _parseGroupBundle(data);
  }

  @override
  Future<GroupDetailsBundle> joinGroup(String groupId) async {
    final res = await _api.post('/groups/$groupId/join', authenticated: true);
    final data = res['data'] as Map<String, dynamic>;
    final bundle = _parseGroupBundle(data);
    await _persistActiveBundle(bundle);
    return bundle;
  }

  @override
  Future<GroupDetailsBundle> addMemberByIdentifier({
    required String groupId,
    required String identifier,
  }) async {
    final res = await _api.post(
      '/groups/$groupId/members',
      body: {'identifier': identifier.trim()},
      authenticated: true,
    );
    final data = res['data'] as Map<String, dynamic>;
    final bundle = _parseGroupBundle(data);
    if (getAssignedGroup()?.id == groupId) {
      await _persistActiveBundle(bundle);
    }
    return bundle;
  }

  @override
  Future<GroupDetailsBundle> removeMember({
    required String groupId,
    required String memberUserId,
  }) async {
    final res = await _api.delete(
      '/groups/$groupId/members/$memberUserId',
      authenticated: true,
    );
    final data = res['data'] as Map<String, dynamic>;
    final bundle = _parseGroupBundle(data);
    if (getAssignedGroup()?.id == groupId) {
      await _persistActiveBundle(bundle);
    }
    return bundle;
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    if (_api.hasSessionTokens) {
      await _api.delete('/groups/$groupId', authenticated: true);
    }
    if (getAssignedGroup()?.id == groupId) {
      await _storage.writeObject(LocalStorageDataSource.keyGroup, null);
      await _storage.writeList(LocalStorageDataSource.keyFeed, const []);
      await _storage.writeList(LocalStorageDataSource.keyGroupMessages, const []);
      await _storage.writeList(LocalStorageDataSource.keyGroupTasks, const []);
    }
    final remainingMyTasks = getMyAssignedTasks()
        .where((t) => t.groupId != groupId)
        .toList();
    await _storage.writeList(
      LocalStorageDataSource.keyMyAssignedTasks,
      remainingMyTasks.map((t) => t.toJson()).toList(),
    );
  }

  @override
  Future<GroupDetailsBundle> createPublicGroup({
    required String name,
    String? description,
    JourneyCategory? category,
    bool isPublic = true,
    List<String>? memberIdentifiers,
    required User user,
    required DateTime now,
  }) async {
    final cleanName = name.trim();
    final cleanInvites = (memberIdentifiers ?? const [])
        .map((s) => s.trim())
        .where((s) => s.length >= 2)
        .toList();
    if (_api.hasSessionTokens) {
      final res = await _api.post(
        '/groups',
        body: {
          'name': cleanName,
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
          if (category != null) 'category': _toApiCategory(category),
          'isPublic': isPublic,
          if (cleanInvites.isNotEmpty) 'memberIdentifiers': cleanInvites,
        },
        authenticated: true,
      );
      final data = res['data'] as Map<String, dynamic>;
      final bundle = _parseGroupBundle(data);
      await _persistActiveBundle(bundle);
      return bundle;
    }

    // Offline fallback
    final resolvedCategory = category ?? JourneyCategory.other;
    final localGroup = AccountabilityGroup(
      id: IdGenerator.next('grp'),
      name: cleanName,
      description: description?.trim(),
      category: resolvedCategory,
      memberCount: 2,
      league: LeagueTier.foundation,
      sampleHealthScore: 100,
      members: [
        GroupMember(
          id: user.id,
          displayName: user.name,
          initials: user.initials,
          joinedAt: now,
          isCurrentUser: true,
          isAdmin: true,
        ),
        GroupMember(
          id: 'finishx_coach',
          displayName: 'FinishX Coach',
          initials: 'FX',
          joinedAt: now,
          isAi: true,
        ),
      ],
      isPublic: isPublic,
      isMember: true,
      isCurrentUserAdmin: true,
      isDemoGroup: false,
    );
    final bundle = GroupDetailsBundle(
      group: localGroup,
      feed: const [],
      messages: const [],
    );
    await _persistActiveBundle(bundle);
    return bundle;
  }

  @override
  Future<List<GroupMessage>> sendMessage({
    required String groupId,
    required String content,
    required User user,
    required DateTime now,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return getGroupMessages();

    if (_api.hasSessionTokens) {
      try {
        final res = await _api.post(
          '/groups/$groupId/messages',
          body: {'content': trimmed},
          authenticated: true,
        );
        final data = res['data'] as Map<String, dynamic>?;
        if (data != null) {
          final created = GroupMessage.fromJson(data);
          final current = getGroupMessages();
          final updated = [...current, created];
          if (getAssignedGroup()?.id == groupId) {
            await _storage.writeList(
              LocalStorageDataSource.keyGroupMessages,
              updated.map((m) => m.toJson()).toList(),
            );
          }
          return updated;
        }
      } catch (_) {
        // Fall through to local append if offline
      }
    }

    final localMsg = GroupMessage(
      id: IdGenerator.next('msg'),
      groupId: groupId,
      userId: user.id,
      senderName: user.name,
      senderFirstName: user.firstName,
      senderAvatarUrl: user.avatarUrl,
      content: trimmed,
      createdAt: now,
      isCurrentUser: true,
    );
    final updated = [...getGroupMessages(), localMsg];
    if (getAssignedGroup()?.id == groupId) {
      await _storage.writeList(
        LocalStorageDataSource.keyGroupMessages,
        updated.map((m) => m.toJson()).toList(),
      );
    }
    return updated;
  }

  @override
  Future<AccountabilityGroup> assignGroupForCategory({
    required JourneyCategory category,
    required User user,
    required DateTime now,
  }) async {
    // Try fetching the real server-assigned group first (created automatically on POST /journeys)
    final remote = await refreshMyGroup();
    if (remote != null) {
      return remote.group;
    }

    // Offline / local fallback: user + FinishX Coach
    final soloGroup = AccountabilityGroup(
      id: 'grp_${category.name}_local',
      name: '${category.label} Group #1',
      description: 'Active ${category.label.toLowerCase()} accountability circle.',
      category: category,
      memberCount: 2,
      league: LeagueTier.foundation,
      sampleHealthScore: 100,
      members: [
        GroupMember(
          id: user.id,
          displayName: user.name,
          initials: user.initials,
          joinedAt: now,
          isCurrentUser: true,
          isAdmin: true,
        ),
        GroupMember(
          id: 'finishx_coach',
          displayName: 'FinishX Coach',
          initials: 'FX',
          joinedAt: now,
          isAi: true,
        ),
      ],
      isMember: true,
      isCurrentUserAdmin: true,
      isDemoGroup: false,
    );

    await _storage.writeObject(
      LocalStorageDataSource.keyGroup,
      soloGroup.toJson(),
    );
    await _storage.writeList(LocalStorageDataSource.keyFeed, const []);
    await _storage.writeList(LocalStorageDataSource.keyGroupMessages, const []);
    return soloGroup;
  }

  @override
  Future<List<FeedActivity>> recordSystemMilestone({
    required User user,
    required FeedActivityType type,
    required String message,
    String? detailText,
    String? targetGroupId,
    required DateTime now,
  }) async {
    final activeGroup = getAssignedGroup();
    final resolvedGroupId = targetGroupId ?? activeGroup?.id;
    if (resolvedGroupId == null || resolvedGroupId.isEmpty) {
      return getGroupFeed();
    }

    if (_api.hasSessionTokens && !resolvedGroupId.endsWith('_local')) {
      try {
        final res = await _api.post(
          '/groups/$resolvedGroupId/activities',
          body: {
            'type': _toApiActivityType(type),
            'message': message,
            if (detailText != null && detailText.isNotEmpty)
              'detailText': detailText,
          },
          authenticated: true,
        );
        final data = res['data'] as Map<String, dynamic>?;
        if (data != null) {
          final created = _parseFeedActivity(data);
          if (activeGroup?.id == resolvedGroupId) {
            final updated = [created, ...getGroupFeed()];
            await _storage.writeList(
              LocalStorageDataSource.keyFeed,
              updated.map((e) => e.toJson()).toList(),
            );
            return updated;
          }
          return getGroupFeed();
        }
      } catch (_) {
        // Offline-first local fallback
      }
    }

    if (activeGroup?.id != resolvedGroupId) {
      return getGroupFeed();
    }

    final current = getGroupFeed();
    final activity = FeedActivity(
      id: IdGenerator.next('feed'),
      groupId: resolvedGroupId,
      actorName: user.firstName,
      actorInitials: user.initials,
      type: type,
      message: message,
      detailText: detailText,
      createdAt: now,
      isCurrentUser: true,
      reactions: const [
        FeedReaction(type: ReactionType.applause, count: 0),
        FeedReaction(type: ReactionType.fire, count: 0),
        FeedReaction(type: ReactionType.strength, count: 0),
        FeedReaction(type: ReactionType.celebration, count: 0),
      ],
    );

    final updated = [activity, ...current];
    await _storage.writeList(
      LocalStorageDataSource.keyFeed,
      updated.map((e) => e.toJson()).toList(),
    );
    return updated;
  }

  @override
  Future<List<FeedActivity>> toggleReaction({
    required String activityId,
    required ReactionType reactionType,
  }) async {
    final current = getGroupFeed();
    final updated = current.map((activity) {
      if (activity.id != activityId) return activity;
      final reactions = activity.reactions.map((r) {
        if (r.type != reactionType) return r;
        return r.toggleCurrentUser();
      }).toList();
      return activity.copyWith(reactions: reactions);
    }).toList();

    await _storage.writeList(
      LocalStorageDataSource.keyFeed,
      updated.map((e) => e.toJson()).toList(),
    );

    if (_api.hasSessionTokens && !activityId.startsWith('feed_')) {
      try {
        await _api.post(
          '/groups/activities/$activityId/react',
          body: {'reactionType': _toApiReactionType(reactionType)},
          authenticated: true,
        );
      } catch (_) {
        // Keep optimistic local reaction
      }
    }
    return updated;
  }

  @override
  Future<List<GroupTask>> createTasks({
    required String groupId,
    required List<String> titles,
    String? assignedToUserId,
    String? assignedToIdentifier,
    DateTime? dueDate,
  }) async {
    final cleaned = titles
        .map((t) => t.trim())
        .where((t) => t.length >= 2)
        .toList();
    if (cleaned.isEmpty) return const [];

    final res = await _api.post(
      '/groups/$groupId/tasks',
      body: {
        if (cleaned.length == 1) 'title': cleaned.first,
        if (cleaned.length > 1) 'titles': cleaned,
        if (assignedToUserId != null && assignedToUserId.isNotEmpty)
          'assignedToUserId': assignedToUserId,
        if (assignedToIdentifier != null && assignedToIdentifier.trim().isNotEmpty)
          'assignedToIdentifier': assignedToIdentifier.trim(),
        if (dueDate != null) 'dueDate': dueDate.toUtc().toIso8601String(),
      },
      authenticated: true,
    );
    final data = res['data'] as Map<String, dynamic>;
    final rawList = data['tasks'] as List<dynamic>?;
    final createdTasks = rawList != null && rawList.isNotEmpty
        ? rawList
              .whereType<Map<String, dynamic>>()
              .map(GroupTask.fromJson)
              .toList()
        : [GroupTask.fromJson(data)];

    if (getAssignedGroup()?.id == groupId) {
      final updated = [...createdTasks, ...getGroupTasks()];
      await _storage.writeList(
        LocalStorageDataSource.keyGroupTasks,
        updated.map((t) => t.toJson()).toList(),
      );
    }
    final assignedToMe = createdTasks.where((t) => t.isAssignedToMe).toList();
    if (assignedToMe.isNotEmpty) {
      final myUpdated = [...assignedToMe, ...getMyAssignedTasks()];
      await _storage.writeList(
        LocalStorageDataSource.keyMyAssignedTasks,
        myUpdated.map((t) => t.toJson()).toList(),
      );
    }
    return createdTasks;
  }

  @override
  Future<GroupTask> toggleTaskStatus({
    required String groupId,
    required String taskId,
    required bool completed,
  }) async {
    final res = await _api.patch(
      '/groups/$groupId/tasks/$taskId',
      body: {'status': completed ? 'COMPLETED' : 'PENDING'},
      authenticated: true,
    );
    final data = res['data'] as Map<String, dynamic>;
    final updatedTask = GroupTask.fromJson(data);

    final updatedGroupTasks = getGroupTasks()
        .map((t) => t.id == taskId ? updatedTask : t)
        .toList();
    await _storage.writeList(
      LocalStorageDataSource.keyGroupTasks,
      updatedGroupTasks.map((t) => t.toJson()).toList(),
    );

    final updatedMyTasks = getMyAssignedTasks()
        .map((t) => t.id == taskId ? updatedTask : t)
        .toList();
    await _storage.writeList(
      LocalStorageDataSource.keyMyAssignedTasks,
      updatedMyTasks.map((t) => t.toJson()).toList(),
    );

    return updatedTask;
  }

  @override
  Future<void> deleteTask({
    required String groupId,
    required String taskId,
  }) async {
    await _api.delete('/groups/$groupId/tasks/$taskId', authenticated: true);
    final updatedGroupTasks = getGroupTasks().where((t) => t.id != taskId).toList();
    await _storage.writeList(
      LocalStorageDataSource.keyGroupTasks,
      updatedGroupTasks.map((t) => t.toJson()).toList(),
    );
    final updatedMyTasks = getMyAssignedTasks().where((t) => t.id != taskId).toList();
    await _storage.writeList(
      LocalStorageDataSource.keyMyAssignedTasks,
      updatedMyTasks.map((t) => t.toJson()).toList(),
    );
  }

  Future<void> _persistActiveBundle(GroupDetailsBundle bundle) async {
    await _storage.writeObject(
      LocalStorageDataSource.keyGroup,
      bundle.group.toJson(),
    );
    await _storage.writeList(
      LocalStorageDataSource.keyFeed,
      bundle.feed.map((f) => f.toJson()).toList(),
    );
    await _storage.writeList(
      LocalStorageDataSource.keyGroupMessages,
      bundle.messages.map((m) => m.toJson()).toList(),
    );
    await _storage.writeList(
      LocalStorageDataSource.keyGroupTasks,
      bundle.tasks.map((t) => t.toJson()).toList(),
    );
  }

  GroupDetailsBundle _parseGroupBundle(Map<String, dynamic> data) {
    final group = _parseGroupSummary(data);
    final rawFeed = data['feed'] as List<dynamic>? ?? const [];
    final feed = rawFeed
        .whereType<Map<String, dynamic>>()
        .map(_parseFeedActivity)
        .toList();
    final rawMessages = data['messages'] as List<dynamic>? ?? const [];
    final messages = rawMessages
        .whereType<Map<String, dynamic>>()
        .map(GroupMessage.fromJson)
        .toList();
    final rawTasks = data['tasks'] as List<dynamic>? ?? const [];
    final tasks = rawTasks
        .whereType<Map<String, dynamic>>()
        .map(GroupTask.fromJson)
        .toList();
    return GroupDetailsBundle(
      group: group,
      feed: feed,
      messages: messages,
      tasks: tasks,
    );
  }

  AccountabilityGroup _parseGroupSummary(Map<String, dynamic> data) {
    final rawMembers = data['members'] as List<dynamic>? ?? const [];
    final members = rawMembers.whereType<Map<String, dynamic>>().map((m) {
      final name = (m['name'] as String?) ?? (m['firstName'] as String?) ?? 'Member';
      final isAi =
          (m['isAi'] as bool?) ??
          (name.trim().toLowerCase() == 'finishx coach');
      final isAdmin =
          (m['isAdmin'] as bool?) ??
          ((m['role'] as String?)?.toUpperCase() == 'LEADER');
      final initials = isAi ? 'FX' : _initialsFor(name);
      return GroupMember(
        id: (m['id'] as String?) ?? '',
        displayName: name,
        initials: initials,
        avatarUrl: m['avatarUrl'] as String?,
        joinedAt:
            DateTime.tryParse((m['joinedAt'] as String?) ?? '') ??
            DateTime.now(),
        isCurrentUser: (m['isCurrentUser'] as bool?) ?? false,
        isAi: isAi,
        isAdmin: isAdmin,
      );
    }).toList();

    // Always ensure FinishX Coach is visible as part of the group
    if (!members.any((m) => m.isAi)) {
      members.add(
        GroupMember(
          id: 'finishx_coach',
          displayName: 'FinishX Coach',
          initials: 'FX',
          joinedAt: DateTime.now(),
          isAi: true,
        ),
      );
    }

    final humanMembers = members.where((m) => !m.isAi).toList();
    final isCurrentUserAdmin =
        (data['isCurrentUserAdmin'] as bool?) ??
        members.any((m) => m.isCurrentUser && m.isAdmin) ||
        (humanMembers.length == 1 && humanMembers.first.isCurrentUser);

    final recentFeed = (data['recentFeed'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_parseFeedActivity)
        .toList();

    final recentMessages = (data['recentMessages'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GroupMessage.fromJson)
        .toList();

    return AccountabilityGroup(
      id: (data['id'] as String?) ?? '',
      name: (data['name'] as String?) ?? 'FinishX Group',
      description: data['description'] as String?,
      category: _fromApiCategory(data['category'] as String?),
      memberCount: (data['memberCount'] as int?) ?? members.length,
      league: _fromApiLeague(data['league'] as String?),
      sampleHealthScore: (data['healthScore'] as int?) ?? 100,
      members: members,
      isPublic: (data['isPublic'] as bool?) ?? true,
      isMember: (data['isMember'] as bool?) ?? true,
      isCurrentUserAdmin: isCurrentUserAdmin,
      messageCount: (data['messageCount'] as int?) ?? recentMessages.length,
      activityCount: (data['activityCount'] as int?) ?? recentFeed.length,
      recentFeed: recentFeed,
      recentMessages: recentMessages,
      isDemoGroup: false,
    );
  }

  FeedActivity _parseFeedActivity(Map<String, dynamic> json) {
    final actorName =
        (json['actorName'] as String?) ??
        (json['actorFullName'] as String?) ??
        'Member';
    final rawReactions = json['reactions'] as List<dynamic>? ?? const [];
    final reactions = rawReactions.isEmpty
        ? const [
            FeedReaction(type: ReactionType.applause, count: 0),
            FeedReaction(type: ReactionType.fire, count: 0),
            FeedReaction(type: ReactionType.strength, count: 0),
            FeedReaction(type: ReactionType.celebration, count: 0),
          ]
        : rawReactions.whereType<Map<String, dynamic>>().map((r) {
            return FeedReaction(
              type: _fromApiReactionType(r['type'] as String?),
              count: (r['count'] as int?) ?? 0,
              reactedByCurrentUser:
                  (r['reactedByCurrentUser'] as bool?) ?? false,
            );
          }).toList();

    return FeedActivity(
      id: (json['id'] as String?) ?? '',
      groupId: (json['groupId'] as String?) ?? '',
      actorName: actorName,
      actorInitials: _initialsFor(actorName),
      type: _fromApiActivityType(json['type'] as String?),
      message: (json['message'] as String?) ?? '',
      detailText: json['detailText'] as String?,
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      isCurrentUser: (json['isCurrentUser'] as bool?) ?? false,
      reactions: reactions,
    );
  }

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'FX';
    if (parts.length == 1) {
      final w = parts.first;
      return w.substring(0, w.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _toApiCategory(JourneyCategory c) => switch (c) {
    JourneyCategory.dataScience => 'DATA_SCIENCE',
    JourneyCategory.softwareEngineering => 'SOFTWARE_ENGINEERING',
    JourneyCategory.cybersecurity => 'CYBERSECURITY',
    JourneyCategory.productManagement => 'PRODUCT_MANAGEMENT',
    JourneyCategory.marketing => 'MARKETING',
    JourneyCategory.entrepreneurship => 'ENTREPRENEURSHIP',
    JourneyCategory.personalDevelopment => 'PERSONAL_DEVELOPMENT',
    JourneyCategory.languages => 'LANGUAGES',
    JourneyCategory.fitness => 'FITNESS',
    JourneyCategory.other => 'OTHER',
  };

  JourneyCategory _fromApiCategory(String? raw) => switch (raw) {
    'DATA_SCIENCE' => JourneyCategory.dataScience,
    'SOFTWARE_ENGINEERING' => JourneyCategory.softwareEngineering,
    'CYBERSECURITY' => JourneyCategory.cybersecurity,
    'PRODUCT_MANAGEMENT' => JourneyCategory.productManagement,
    'MARKETING' => JourneyCategory.marketing,
    'ENTREPRENEURSHIP' => JourneyCategory.entrepreneurship,
    'PERSONAL_DEVELOPMENT' => JourneyCategory.personalDevelopment,
    'LANGUAGES' => JourneyCategory.languages,
    'FITNESS' => JourneyCategory.fitness,
    _ => JourneyCategory.other,
  };

  LeagueTier _fromApiLeague(String? raw) => switch (raw) {
    'MOMENTUM' => LeagueTier.momentum,
    'RESOLUTE' => LeagueTier.resolute,
    'VANGUARD' => LeagueTier.vanguard,
    'SUMMIT' => LeagueTier.summit,
    _ => LeagueTier.foundation,
  };

  String _toApiActivityType(FeedActivityType t) => switch (t) {
    FeedActivityType.sessionCompleted => 'SESSION_COMPLETED',
    FeedActivityType.consistencyStreak => 'CONSISTENCY_STREAK',
    FeedActivityType.weeklyCommitmentCompleted => 'WEEKLY_COMMITMENT_COMPLETED',
    FeedActivityType.progressShared => 'PROGRESS_SHARED',
    FeedActivityType.journeyCompleted => 'JOURNEY_COMPLETED',
  };

  FeedActivityType _fromApiActivityType(String? raw) => switch (raw) {
    'SESSION_COMPLETED' => FeedActivityType.sessionCompleted,
    'CONSISTENCY_STREAK' => FeedActivityType.consistencyStreak,
    'WEEKLY_COMMITMENT_COMPLETED' => FeedActivityType.weeklyCommitmentCompleted,
    'JOURNEY_COMPLETED' => FeedActivityType.journeyCompleted,
    _ => FeedActivityType.progressShared,
  };

  String _toApiReactionType(ReactionType r) => switch (r) {
    ReactionType.applause => 'APPLAUSE',
    ReactionType.fire => 'FIRE',
    ReactionType.strength => 'STRENGTH',
    ReactionType.celebration => 'CELEBRATION',
  };

  ReactionType _fromApiReactionType(String? raw) => switch (raw) {
    'APPLAUSE' => ReactionType.applause,
    'STRENGTH' => ReactionType.strength,
    'CELEBRATION' => ReactionType.celebration,
    _ => ReactionType.fire,
  };
}
