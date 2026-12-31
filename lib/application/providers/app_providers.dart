import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/push_notification_service.dart';
import '../../data/datasources/finishx_api_client.dart';
import '../../data/datasources/local_storage_datasource.dart';
import '../../data/datasources/remote_sync_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/group_repository.dart';
import '../../data/repositories/journey_repository.dart';
import '../../data/repositories/sync_repository.dart';
import '../../domain/enums/app_enums.dart';
import '../../domain/models/accountability_group.dart';
import '../../domain/models/app_notification.dart';
import '../../domain/models/commitment_day.dart';
import '../../domain/models/feed_activity.dart';
import '../../domain/models/group_message.dart';
import '../../domain/models/group_task.dart';
import '../../domain/models/journey.dart';
import '../../domain/models/journey_archive.dart';
import '../../domain/models/journey_queue_item.dart';
import '../../domain/models/journey_update.dart';
import '../../domain/models/learning_resource.dart';
import '../../domain/models/session.dart';
import '../../domain/models/session_reflection.dart';
import '../../domain/models/sync_status.dart';
import '../../domain/models/user.dart';
import '../../domain/models/weekly_reflection.dart';
import '../../domain/services/commitment_calculator.dart';
import '../../domain/services/journey_rules_service.dart';
import '../../domain/services/progress_metrics_service.dart';
import 'courses_provider.dart';

// --- Infrastructure & Services ---

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

/// Injectable clock function so time-sensitive rules are deterministic in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final localStorageProvider = Provider<LocalStorageDataSource>((ref) {
  return LocalStorageDataSource(ref.watch(sharedPreferencesProvider));
});

final apiClientProvider = Provider<FinishXApiClient>((ref) {
  return FinishXApiClient(storage: ref.watch(localStorageProvider));
});

final remoteSyncDataSourceProvider = Provider<RemoteSyncDataSource>((ref) {
  return HttpRemoteSyncDataSource(apiClient: ref.watch(apiClientProvider));
});

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService(
    storage: ref.watch(localStorageProvider),
    remoteSync: ref.watch(remoteSyncDataSourceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final commitmentCalculatorProvider = Provider<CommitmentCalculator>((ref) {
  return const CommitmentCalculator();
});

final journeyRulesServiceProvider = Provider<JourneyRulesService>((ref) {
  return const JourneyRulesService();
});

final progressMetricsServiceProvider = Provider<ProgressMetricsService>((ref) {
  return ProgressMetricsService(
    calculator: ref.watch(commitmentCalculatorProvider),
  );
});

// --- Repositories ---

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return HybridCloudAuthRepository(
    storage: ref.watch(localStorageProvider),
    apiClient: ref.watch(apiClientProvider),
  );
});

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(
    storage: ref.watch(localStorageProvider),
    remote: ref.watch(remoteSyncDataSourceProvider),
  );
});

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return HybridCloudGroupRepository(
    storage: ref.watch(localStorageProvider),
    apiClient: ref.watch(apiClientProvider),
  );
});

final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  return JourneyRepository(
    storage: ref.watch(localStorageProvider),
    syncRepository: ref.watch(syncRepositoryProvider),
    calculator: ref.watch(commitmentCalculatorProvider),
    rules: ref.watch(journeyRulesServiceProvider),
    metrics: ref.watch(progressMetricsServiceProvider),
  );
});

// --- 1. Auth Controller ---

class AuthState {
  const AuthState({
    required this.user,
    required this.isExternalAuthConfigured,
    required this.showWelcomeBackBanner,
  });

  final User? user;
  final bool isExternalAuthConfigured;
  final bool showWelcomeBackBanner;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    User? user,
    bool clearUser = false,
    bool? showWelcomeBackBanner,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isExternalAuthConfigured: isExternalAuthConfigured,
      showWelcomeBackBanner:
          showWelcomeBackBanner ?? this.showWelcomeBackBanner,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref)
    : super(
        AuthState(
          user: _ref.read(authRepositoryProvider).getCurrentUser(),
          isExternalAuthConfigured: _ref
              .read(authRepositoryProvider)
              .isExternalAuthConfigured,
          showWelcomeBackBanner: _ref
              .read(journeyRulesServiceProvider)
              .shouldShowWelcomeBack(
                previousLastActiveAt:
                    _ref
                        .read(authRepositoryProvider)
                        .getPreviousLastActiveAt() ??
                    _ref.read(authRepositoryProvider).getCurrentUser()?.lastActiveAt,
                now: _ref.read(clockProvider)(),
              ),
        ),
      );

  final Ref _ref;

  AuthRepository get _repo => _ref.read(authRepositoryProvider);
  JourneyRulesService get _rules => _ref.read(journeyRulesServiceProvider);
  DateTime _now() => _ref.read(clockProvider)();

  void _reloadAllAccountScopedControllers() {
    _ref.read(journeyWorkspaceProvider.notifier).reloadFromStorage();
    _ref.read(groupControllerProvider.notifier).reload();
    _ref.read(archiveQueueControllerProvider.notifier).reload(clearLatest: true);
    _ref.read(notificationsControllerProvider.notifier).reload();
    _ref.read(coursesControllerProvider.notifier).reloadFromStorage();
    _ref.read(syncControllerProvider.notifier).refresh();
  }

  Future<User> signIn({
    required AuthProviderType provider,
    required String displayName,
    required String email,
    String? password,
    String? googleIdToken,
    String? avatarUrl,
    bool isSignIn = false,
  }) async {
    final prevUser = _repo.getCurrentUser();
    final user = await _repo.signInWithProvider(
      provider: provider,
      displayName: displayName,
      email: email,
      password: password,
      googleIdToken: googleIdToken,
      avatarUrl: avatarUrl,
      isSignIn: isSignIn,
    );

    final sameUser = prevUser != null && prevUser.id == user.id;

    state = AuthState(
      user: user,
      isExternalAuthConfigured: _repo.isExternalAuthConfigured,
      showWelcomeBackBanner: sameUser
          ? _rules.shouldShowWelcomeBack(
              previousLastActiveAt: prevUser.lastActiveAt,
              now: _now(),
            )
          : false,
    );

    // Immediately reset in-memory state so no old account data can leak
    _reloadAllAccountScopedControllers();

    // Hydrate this account's real journey & group from Render backend if available
    final snapshot = await _ref
        .read(remoteSyncDataSourceProvider)
        .fetchDashboardSnapshot();
    if (snapshot != null) {
      await _ref
          .read(journeyRepositoryProvider)
          .hydrateFromDashboardSnapshot(
            snapshot: snapshot,
            userId: user.id,
            now: _now(),
          );
      _ref.read(journeyWorkspaceProvider.notifier).reloadFromStorage();
    }
    await _ref.read(groupControllerProvider.notifier).refreshMyGroup();

    // Register FCM push token for the signed-in user (non-blocking)
    _ref.read(pushNotificationServiceProvider).initAndSyncToken();
    return user;
  }

  Future<void> updateDisplayName(String name) async {
    final updated = await _repo.updateProfile(displayName: name);
    state = state.copyWith(user: updated);
  }

  Future<void> updateAvatar(String? avatarUrl, {bool clearAvatar = false}) async {
    final updated = await _repo.updateProfile(
      avatarUrl: avatarUrl,
      clearAvatar: clearAvatar,
    );
    state = state.copyWith(user: updated);
  }

  void dismissWelcomeBack() {
    state = state.copyWith(showWelcomeBackBanner: false);
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = state.copyWith(clearUser: true, showWelcomeBackBanner: false);
    _reloadAllAccountScopedControllers();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);

// --- 2. Sync Controller ---

class SyncController extends StateNotifier<SyncStatus> {
  SyncController(this._repo) : super(_repo.getCurrentStatus());

  final SyncRepository _repo;

  void refresh() {
    state = _repo.getCurrentStatus();
  }

  Future<void> toggleOfflineMode(bool offline) async {
    state = await _repo.setOfflineMode(offline);
  }

  Future<void> attemptSyncNow() async {
    state = await _repo.attemptSynchronisation();
  }
}

final syncControllerProvider =
    StateNotifierProvider<SyncController, SyncStatus>(
      (ref) => SyncController(ref.watch(syncRepositoryProvider)),
    );

// --- 3. Group & Community Feed + Chat Controller ---

class GroupCommunityState {
  const GroupCommunityState({
    required this.group,
    required this.feed,
    required this.messages,
    this.tasks = const [],
    this.myAssignedTasks = const [],
    this.myGroups = const [],
    this.discoveredGroups = const [],
    this.isRefreshing = false,
    this.isDiscoverLoading = false,
  });

  final AccountabilityGroup? group;
  final List<FeedActivity> feed;
  final List<GroupMessage> messages;
  final List<GroupTask> tasks;
  final List<GroupTask> myAssignedTasks;
  final List<AccountabilityGroup> myGroups;
  final List<AccountabilityGroup> discoveredGroups;
  final bool isRefreshing;
  final bool isDiscoverLoading;

  GroupCommunityState copyWith({
    AccountabilityGroup? group,
    bool clearGroup = false,
    List<FeedActivity>? feed,
    List<GroupMessage>? messages,
    List<GroupTask>? tasks,
    List<GroupTask>? myAssignedTasks,
    List<AccountabilityGroup>? myGroups,
    List<AccountabilityGroup>? discoveredGroups,
    bool? isRefreshing,
    bool? isDiscoverLoading,
  }) {
    return GroupCommunityState(
      group: clearGroup ? null : (group ?? this.group),
      feed: feed ?? this.feed,
      messages: messages ?? this.messages,
      tasks: tasks ?? this.tasks,
      myAssignedTasks: myAssignedTasks ?? this.myAssignedTasks,
      myGroups: myGroups ?? this.myGroups,
      discoveredGroups: discoveredGroups ?? this.discoveredGroups,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isDiscoverLoading: isDiscoverLoading ?? this.isDiscoverLoading,
    );
  }
}

class GroupController extends StateNotifier<GroupCommunityState> {
  GroupController(this._repo)
    : super(
        GroupCommunityState(
          group: _repo.getAssignedGroup(),
          feed: _repo.getGroupFeed(),
          messages: _repo.getGroupMessages(),
          tasks: _repo.getGroupTasks(),
          myAssignedTasks: _repo.getMyAssignedTasks(),
        ),
      );

  final GroupRepository _repo;

  void reload() {
    state = GroupCommunityState(
      group: _repo.getAssignedGroup(),
      feed: _repo.getGroupFeed(),
      messages: _repo.getGroupMessages(),
      tasks: _repo.getGroupTasks(),
      myAssignedTasks: _repo.getMyAssignedTasks(),
      discoveredGroups: const [],
    );
  }

  Future<void> refreshMyGroup() async {
    state = state.copyWith(isRefreshing: true);
    try {
      final bundle = await _repo.refreshMyGroup();
      if (bundle != null) {
        state = state.copyWith(
          group: bundle.group,
          feed: bundle.feed,
          messages: bundle.messages,
          tasks: bundle.tasks,
          isRefreshing: false,
        );
      } else {
        state = state.copyWith(
          group: _repo.getAssignedGroup(),
          feed: _repo.getGroupFeed(),
          messages: _repo.getGroupMessages(),
          tasks: _repo.getGroupTasks(),
          isRefreshing: false,
        );
      }
    } catch (_) {
      state = state.copyWith(isRefreshing: false);
    }
  }

  Future<void> refreshMyAssignedTasks() async {
    try {
      final myTasks = await _repo.refreshMyAssignedTasks();
      state = state.copyWith(myAssignedTasks: myTasks);
    } catch (_) {
      // Keep cached tasks
    }
  }

  Future<void> loadMyGroups() async {
    try {
      final list = await _repo.fetchMyGroups();
      state = state.copyWith(myGroups: list);
    } catch (_) {
      if (state.myGroups.isEmpty && state.group != null) {
        state = state.copyWith(myGroups: [state.group!]);
      }
    }
  }

  Future<void> loadDiscoverGroups({
    JourneyCategory? category,
    String? search,
  }) async {
    state = state.copyWith(isDiscoverLoading: true);
    try {
      final list = await _repo.discoverGroups(
        category: category,
        search: search,
      );
      state = state.copyWith(
        discoveredGroups: list,
        isDiscoverLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isDiscoverLoading: false);
    }
  }

  Future<GroupDetailsBundle> fetchGroupDetails(String groupId) {
    return _repo.fetchGroupDetails(groupId);
  }

  Future<AccountabilityGroup> joinGroup(String groupId) async {
    final bundle = await _repo.joinGroup(groupId);
    final updatedDiscovered = state.discoveredGroups
        .map(
          (g) => g.id == groupId
              ? g.copyWith(
                  isMember: true,
                  memberCount: bundle.group.memberCount,
                )
              : g,
        )
        .toList();
    state = state.copyWith(
      group: bundle.group,
      feed: bundle.feed,
      messages: bundle.messages,
      tasks: bundle.tasks,
      discoveredGroups: updatedDiscovered,
    );
    return bundle.group;
  }

  Future<AccountabilityGroup> addMemberByIdentifier({
    required String groupId,
    required String identifier,
  }) async {
    final bundle = await _repo.addMemberByIdentifier(
      groupId: groupId,
      identifier: identifier,
    );
    if (state.group?.id == groupId) {
      state = state.copyWith(
        group: bundle.group,
        feed: bundle.feed,
        messages: bundle.messages,
        tasks: bundle.tasks,
      );
    }
    return bundle.group;
  }

  Future<AccountabilityGroup> removeMember({
    required String groupId,
    required String memberUserId,
  }) async {
    final bundle = await _repo.removeMember(
      groupId: groupId,
      memberUserId: memberUserId,
    );
    if (state.group?.id == groupId) {
      state = state.copyWith(
        group: bundle.group,
        feed: bundle.feed,
        messages: bundle.messages,
        tasks: bundle.tasks,
      );
    }
    return bundle.group;
  }

  Future<void> deleteGroup(String groupId) async {
    await _repo.deleteGroup(groupId);
    final updatedDiscovered = state.discoveredGroups
        .where((g) => g.id != groupId)
        .toList();
    final updatedMyTasks = state.myAssignedTasks
        .where((t) => t.groupId != groupId)
        .toList();
    if (state.group?.id == groupId) {
      state = state.copyWith(
        clearGroup: true,
        feed: const [],
        messages: const [],
        tasks: const [],
        myAssignedTasks: updatedMyTasks,
        discoveredGroups: updatedDiscovered,
      );
      await refreshMyGroup();
    } else {
      state = state.copyWith(
        myAssignedTasks: updatedMyTasks,
        discoveredGroups: updatedDiscovered,
      );
    }
  }

  Future<AccountabilityGroup> createPublicGroup({
    required String name,
    String? description,
    JourneyCategory? category,
    bool isPublic = true,
    List<String>? memberIdentifiers,
    required User user,
    required DateTime now,
  }) async {
    final bundle = await _repo.createPublicGroup(
      name: name,
      description: description,
      category: category,
      isPublic: isPublic,
      memberIdentifiers: memberIdentifiers,
      user: user,
      now: now,
    );
    final updatedDiscovered = isPublic
        ? [
            bundle.group,
            ...state.discoveredGroups.where((g) => g.id != bundle.group.id),
          ]
        : state.discoveredGroups;
    final updatedMyGroups = [
      bundle.group,
      ...state.myGroups.where((g) => g.id != bundle.group.id),
    ];
    state = state.copyWith(
      group: bundle.group,
      feed: bundle.feed,
      messages: bundle.messages,
      tasks: bundle.tasks,
      myGroups: updatedMyGroups,
      discoveredGroups: updatedDiscovered,
    );
    return bundle.group;
  }

  Future<List<GroupTask>> createTasks({
    required String groupId,
    required List<String> titles,
    String? assignedToUserId,
    String? assignedToIdentifier,
    DateTime? dueDate,
  }) async {
    final created = await _repo.createTasks(
      groupId: groupId,
      titles: titles,
      assignedToUserId: assignedToUserId,
      assignedToIdentifier: assignedToIdentifier,
      dueDate: dueDate,
    );
    final assignedToMe = created.where((t) => t.isAssignedToMe).toList();
    state = state.copyWith(
      tasks: state.group?.id == groupId ? [...created, ...state.tasks] : state.tasks,
      myAssignedTasks: assignedToMe.isNotEmpty
          ? [...assignedToMe, ...state.myAssignedTasks]
          : state.myAssignedTasks,
    );
    // Refresh group silently so any auto-added member or feed event syncs
    refreshMyGroup();
    return created;
  }

  Future<GroupTask> toggleTaskStatus({
    required String groupId,
    required String taskId,
    required bool completed,
  }) async {
    // Optimistic update for instant tactile feel
    final optimisticGroupTasks = state.tasks
        .map((t) => t.id == taskId ? t.copyWith(isCompleted: completed) : t)
        .toList();
    final optimisticMyTasks = state.myAssignedTasks
        .map((t) => t.id == taskId ? t.copyWith(isCompleted: completed) : t)
        .toList();
    state = state.copyWith(
      tasks: optimisticGroupTasks,
      myAssignedTasks: optimisticMyTasks,
    );

    final updated = await _repo.toggleTaskStatus(
      groupId: groupId,
      taskId: taskId,
      completed: completed,
    );
    state = state.copyWith(
      tasks: state.tasks.map((t) => t.id == taskId ? updated : t).toList(),
      myAssignedTasks: state.myAssignedTasks
          .map((t) => t.id == taskId ? updated : t)
          .toList(),
    );
    return updated;
  }

  Future<void> deleteTask({
    required String groupId,
    required String taskId,
  }) async {
    await _repo.deleteTask(groupId: groupId, taskId: taskId);
    state = state.copyWith(
      tasks: state.tasks.where((t) => t.id != taskId).toList(),
      myAssignedTasks: state.myAssignedTasks.where((t) => t.id != taskId).toList(),
    );
  }

  Future<void> sendMessage({
    required String groupId,
    required String content,
    required User user,
    required DateTime now,
  }) async {
    final updated = await _repo.sendMessage(
      groupId: groupId,
      content: content,
      user: user,
      now: now,
    );
    if (state.group?.id == groupId) {
      state = state.copyWith(messages: updated);
    }
  }

  Future<AccountabilityGroup> assignForCategory({
    required JourneyCategory category,
    required User user,
    required DateTime now,
  }) async {
    final group = await _repo.assignGroupForCategory(
      category: category,
      user: user,
      now: now,
    );
    state = state.copyWith(
      group: group,
      feed: _repo.getGroupFeed(),
      messages: _repo.getGroupMessages(),
    );
    return group;
  }

  Future<void> publishMilestone({
    required User user,
    required FeedActivityType type,
    required String message,
    String? detailText,
    String? targetGroupId,
    required DateTime now,
  }) async {
    final updatedFeed = await _repo.recordSystemMilestone(
      user: user,
      type: type,
      message: message,
      detailText: detailText,
      targetGroupId: targetGroupId,
      now: now,
    );
    state = state.copyWith(feed: updatedFeed);
  }

  Future<void> toggleReaction(
    String activityId,
    ReactionType reactionType,
  ) async {
    final updatedFeed = await _repo.toggleReaction(
      activityId: activityId,
      reactionType: reactionType,
    );
    state = state.copyWith(feed: updatedFeed);
  }
}

final groupControllerProvider =
    StateNotifierProvider<GroupController, GroupCommunityState>(
      (ref) => GroupController(ref.watch(groupRepositoryProvider)),
    );

// --- 4. Archive & Queue Controller ---

class ArchiveAndQueueState {
  const ArchiveAndQueueState({
    required this.archives,
    required this.queue,
    this.latestCompletedArchive,
  });

  final List<JourneyArchive> archives;
  final List<JourneyQueueItem> queue;
  final JourneyArchive? latestCompletedArchive;

  ArchiveAndQueueState copyWith({
    List<JourneyArchive>? archives,
    List<JourneyQueueItem>? queue,
    JourneyArchive? latestCompletedArchive,
    bool clearLatest = false,
  }) {
    return ArchiveAndQueueState(
      archives: archives ?? this.archives,
      queue: queue ?? this.queue,
      latestCompletedArchive: clearLatest
          ? null
          : (latestCompletedArchive ?? this.latestCompletedArchive),
    );
  }
}

class ArchiveQueueController extends StateNotifier<ArchiveAndQueueState> {
  ArchiveQueueController(this._journeyRepo)
    : super(
        ArchiveAndQueueState(
          archives: _journeyRepo.getArchives(),
          queue: _journeyRepo.getQueueItems(),
        ),
      );

  final JourneyRepository _journeyRepo;

  void reload({JourneyArchive? latestCompleted, bool clearLatest = false}) {
    state = ArchiveAndQueueState(
      archives: _journeyRepo.getArchives(),
      queue: _journeyRepo.getQueueItems(),
      latestCompletedArchive: clearLatest
          ? null
          : (latestCompleted ?? state.latestCompletedArchive),
    );
  }

  Future<void> removeQueuedJourney(String queueItemId) async {
    await _journeyRepo.removeQueueItem(queueItemId);
    reload();
  }
}

final archiveQueueControllerProvider =
    StateNotifierProvider<ArchiveQueueController, ArchiveAndQueueState>(
      (ref) => ArchiveQueueController(ref.watch(journeyRepositoryProvider)),
    );

// --- 5. Notifications Controller ---

class NotificationsController extends StateNotifier<List<AppNotification>> {
  NotificationsController(this._repo) : super(_repo.getNotifications());

  final JourneyRepository _repo;

  void reload() {
    state = _repo.getNotifications();
  }

  Future<void> markAllRead() async {
    await _repo.markAllNotificationsRead();
    reload();
  }
}

final notificationsControllerProvider =
    StateNotifierProvider<NotificationsController, List<AppNotification>>(
      (ref) => NotificationsController(ref.watch(journeyRepositoryProvider)),
    );

// --- 6. Active Journey Workspace Controller ---

class ActiveJourneyWorkspaceState {
  const ActiveJourneyWorkspaceState({
    required this.openJourney,
    required this.sessions,
    required this.reflections,
    required this.updates,
    required this.weeklyReflections,
    this.dismissedMissedSessionId,
  });

  final Journey? openJourney;
  final List<Session> sessions;
  final List<SessionReflection> reflections;
  final List<JourneyUpdate> updates;
  final List<WeeklyReflection> weeklyReflections;
  final String? dismissedMissedSessionId;

  bool get hasOpenJourney => openJourney != null && openJourney!.status.isOpen;

  Session? get activeInProgressSession {
    for (final s in sessions) {
      if (s.status == SessionStatus.inProgress) return s;
    }
    return null;
  }

  ActiveJourneyWorkspaceState copyWith({
    Journey? openJourney,
    bool clearJourney = false,
    List<Session>? sessions,
    List<SessionReflection>? reflections,
    List<JourneyUpdate>? updates,
    List<WeeklyReflection>? weeklyReflections,
    String? dismissedMissedSessionId,
  }) {
    return ActiveJourneyWorkspaceState(
      openJourney: clearJourney ? null : (openJourney ?? this.openJourney),
      sessions: sessions ?? this.sessions,
      reflections: reflections ?? this.reflections,
      updates: updates ?? this.updates,
      weeklyReflections: weeklyReflections ?? this.weeklyReflections,
      dismissedMissedSessionId:
          dismissedMissedSessionId ?? this.dismissedMissedSessionId,
    );
  }
}

class JourneyWorkspaceController
    extends StateNotifier<ActiveJourneyWorkspaceState> {
  JourneyWorkspaceController(this._ref)
    : super(
        ActiveJourneyWorkspaceState(
          openJourney: _ref.read(journeyRepositoryProvider).getOpenJourney(),
          sessions: _ref.read(journeyRepositoryProvider).getSessions(),
          reflections: _ref
              .read(journeyRepositoryProvider)
              .getSessionReflections(),
          updates: _ref.read(journeyRepositoryProvider).getJourneyUpdates(),
          weeklyReflections: _ref
              .read(journeyRepositoryProvider)
              .getWeeklyReflections(),
        ),
      );

  final Ref _ref;

  JourneyRepository get _repo => _ref.read(journeyRepositoryProvider);
  DateTime _now() => _ref.read(clockProvider)();

  void reloadFromStorage() {
    final repo = _repo;
    state = ActiveJourneyWorkspaceState(
      openJourney: repo.getOpenJourney(),
      sessions: repo.getSessions(),
      reflections: repo.getSessionReflections(),
      updates: repo.getJourneyUpdates(),
      weeklyReflections: repo.getWeeklyReflections(),
    );
  }

  void _syncDownstream({JourneyArchive? latestCompleted}) {
    final repo = _repo;
    state = ActiveJourneyWorkspaceState(
      openJourney: repo.getOpenJourney(),
      sessions: repo.getSessions(),
      reflections: repo.getSessionReflections(),
      updates: repo.getJourneyUpdates(),
      weeklyReflections: repo.getWeeklyReflections(),
      dismissedMissedSessionId: state.dismissedMissedSessionId,
    );
    _ref.read(syncControllerProvider.notifier).refresh();
    _ref
        .read(archiveQueueControllerProvider.notifier)
        .reload(latestCompleted: latestCompleted);
    _ref.read(notificationsControllerProvider.notifier).reload();
  }

  Future<void> reconcileTimeline() async {
    final now = _now();
    await _repo.reconcileAndPersist(now);
    _syncDownstream();

    // Schedule repeated catch-up reminders before the next session if a session was missed
    final journey = state.openJourney;
    if (journey != null && journey.status == JourneyStatus.active) {
      final rules = _ref.read(journeyRulesServiceProvider);
      final missed = rules.findUnresolvedMissedSession(state.sessions);
      final push = _ref.read(pushNotificationServiceProvider);
      if (missed != null) {
        final nextSession = rules.findNextCommitmentSession(
          state.sessions,
          now,
        );
        push.scheduleMissedSessionCatchUpReminders(
          journeyName: journey.name,
          now: now,
          nextSessionStart: nextSession?.plannedStartDateTime,
        );
      } else {
        push.cancelMissedSessionCatchUpReminders();
      }
    }
  }

  Future<Journey> createAndSignJourney({
    required String name,
    required JourneyCategory category,
    required LearningResource resource,
    required DateTime startDate,
    required DateTime targetCompletionDate,
    required List<CommitmentDay> commitmentDays,
  }) async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) {
      throw StateError('Please sign in before starting a journey.');
    }
    final now = _now();

    final tempJourney = await _repo.createAndSignJourney(
      userId: user.id,
      name: name,
      category: category,
      resource: resource,
      startDate: startDate,
      targetCompletionDate: targetCompletionDate,
      commitmentDays: commitmentDays,
      groupId: '',
      now: now,
    );

    // Ensure FCM device token is synced so backend pushes arrive immediately
    _ref.read(pushNotificationServiceProvider).initAndSyncToken();

    // Sync journey to Render backend first so PostgreSQL auto-assigns a real active group
    await _ref
        .read(remoteSyncDataSourceProvider)
        .syncJourneyCreated(tempJourney, commitmentDays);

    // Pull the real server-assigned group (or solo local group if offline)
    await _ref
        .read(groupControllerProvider.notifier)
        .assignForCategory(category: category, user: user, now: now);

    _syncDownstream();
    return _repo.getOpenJourney() ?? tempJourney;
  }

  Future<JourneyQueueItem> enqueueFutureJourney({
    required String name,
    required JourneyCategory category,
    required LearningResource resource,
    required DateTime plannedStartDate,
    required DateTime targetCompletionDate,
    required List<CommitmentDay> commitmentDays,
  }) async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) {
      throw StateError('Please sign in first.');
    }
    final item = await _repo.enqueueJourney(
      userId: user.id,
      name: name,
      category: category,
      resource: resource,
      plannedStartDate: plannedStartDate,
      targetCompletionDate: targetCompletionDate,
      commitmentDays: commitmentDays,
      now: _now(),
    );
    _syncDownstream();
    return item;
  }

  Future<Journey> startQueuedJourney(JourneyQueueItem item) async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) throw StateError('Please sign in first.');
    final now = _now();
    final journey = await _repo.startQueuedJourney(
      queueItemId: item.id,
      groupId: '',
      now: now,
    );
    await _ref
        .read(remoteSyncDataSourceProvider)
        .syncJourneyCreated(journey, item.schedule.days);
    await _ref
        .read(groupControllerProvider.notifier)
        .assignForCategory(category: item.category, user: user, now: now);
    _syncDownstream();
    return journey;
  }

  Future<Session> startCatchUpSession(String missedSessionId) async {
    final session = await _repo.startCatchUpSession(
      missedSessionId: missedSessionId,
      now: _now(),
    );
    _syncDownstream();

    final journeyName = state.openJourney?.name ?? 'Catch-Up Session';
    final plannedMinutes = session.durationMinutes.clamp(15, 180);
    final push = _ref.read(pushNotificationServiceProvider);
    await push.cancelMissedSessionCatchUpReminders();
    push.notifySessionStarted(
      journeyName: '$journeyName (Catch-Up)',
      plannedMinutes: plannedMinutes,
    );
    _ref
        .read(remoteSyncDataSourceProvider)
        .notifySessionStartedOnServer(
          journeyName: journeyName,
          plannedMinutes: plannedMinutes,
        );
    return session;
  }

  Future<Session> startSession({String? sessionId}) async {
    final session = await _repo.startSession(sessionId: sessionId, now: _now());
    _syncDownstream();

    final journeyName = state.openJourney?.name ?? 'Focus Session';
    final plannedMinutes = session.plannedEndDateTime
        .difference(session.plannedStartDateTime)
        .inMinutes
        .clamp(15, 180);

    // Fire immediate OS push notification + schedule mid-session motivation pushes
    _ref
        .read(pushNotificationServiceProvider)
        .notifySessionStarted(
          journeyName: journeyName,
          plannedMinutes: plannedMinutes,
        );
    // Notify backend so cloud cron also tracks IN_PROGRESS check-ins
    _ref
        .read(remoteSyncDataSourceProvider)
        .notifySessionStartedOnServer(
          journeyName: journeyName,
          plannedMinutes: plannedMinutes,
        );

    return session;
  }

  Future<Session> extendActiveSession({
    required String sessionId,
    required int addMinutes,
  }) async {
    final now = _now();
    final updated = await _repo.extendActiveSession(
      sessionId: sessionId,
      addMinutes: addMinutes,
      now: now,
    );
    _syncDownstream();

    // Update the ongoing Android notification bar countdown to reflect the added time
    final startedAt = updated.startedAt ?? now;
    final endsAt = startedAt.add(
      Duration(minutes: updated.durationMinutes.clamp(5, 240)),
    );
    _ref
        .read(pushNotificationServiceProvider)
        .showOngoingFocusNotification(
          journeyName: state.openJourney?.name ?? 'Focus Session',
          endsAt: endsAt,
        );
    return updated;
  }

  Future<void> discardIncompleteSession(String sessionId) async {
    await _repo.discardIncompleteSession(sessionId: sessionId, now: _now());
    _syncDownstream();
    final push = _ref.read(pushNotificationServiceProvider);
    await push.cancelOngoingFocusNotification();
    await push.cancelSessionCheckIns();
  }

  Future<Session> endSession(String sessionId) async {
    final now = _now();
    final completed = await _repo.endSession(sessionId: sessionId, now: now);
    _syncDownstream();

    final journeyName = state.openJourney?.name ?? 'Focus Session';
    _ref
        .read(pushNotificationServiceProvider)
        .notifySessionCompleted(journeyName: journeyName);
    _ref.read(remoteSyncDataSourceProvider).notifySessionEndedOnServer();

    final user = _ref.read(authControllerProvider).user;
    final journey = state.openJourney;
    if (user != null && journey != null) {
      await _ref
          .read(groupControllerProvider.notifier)
          .publishMilestone(
            user: user,
            type: FeedActivityType.sessionCompleted,
            message: '${user.firstName} completed a focus session on "${journey.name}".',
            now: now,
          );

      final weekly = _ref
          .read(progressMetricsServiceProvider)
          .evaluateWeeklyCommitment(
            journey: journey,
            sessions: state.sessions,
            now: now,
          );
      if (weekly.targetThisWeek > 0 &&
          weekly.completedThisWeek == weekly.targetThisWeek) {
        await _ref
            .read(groupControllerProvider.notifier)
            .publishMilestone(
              user: user,
              type: FeedActivityType.weeklyCommitmentCompleted,
              message: '${user.firstName} completed their weekly commitment.',
              now: now,
            );
      }
    }
    return completed;
  }

  Future<void> recordReflection({
    required String sessionId,
    required SessionFeeling feeling,
  }) async {
    await _repo.saveSessionReflection(
      sessionId: sessionId,
      feeling: feeling,
      now: _now(),
    );
    _syncDownstream();
  }

  Future<void> addJourneyUpdate({
    required String text,
    String? sessionId,
    String? targetGroupId,
    bool shareToGroup = true,
  }) async {
    if (text.trim().isEmpty) return;
    final now = _now();
    await _repo.createJourneyUpdate(text: text, sessionId: sessionId, now: now);
    _syncDownstream();

    final user = _ref.read(authControllerProvider).user;
    final journey = state.openJourney;
    if (user != null && shareToGroup) {
      final headline = journey != null
          ? '${user.firstName} shared a journey update on "${journey.name}".'
          : '${user.firstName} shared progress on their journey.';
      await _ref
          .read(groupControllerProvider.notifier)
          .publishMilestone(
            user: user,
            type: FeedActivityType.progressShared,
            message: headline,
            detailText: text.trim(),
            targetGroupId: targetGroupId,
            now: now,
          );
    }
  }

  Future<void> submitWeeklyCheckIn({
    required WeeklyCompletionAnswer completedCommitments,
    required String biggestWin,
    required String biggestChallenge,
    required String nextWeekFocus,
  }) async {
    await _repo.submitWeeklyReflection(
      completedCommitments: completedCommitments,
      biggestWin: biggestWin,
      biggestChallenge: biggestChallenge,
      nextWeekFocus: nextWeekFocus,
      now: _now(),
    );
    _syncDownstream();
  }

  Future<void> updateCommitmentSchedule(List<CommitmentDay> newDays) async {
    await _repo.updateSchedule(newDays: newDays, now: _now());
    _syncDownstream();
  }

  Future<void> updateFutureStartDate(DateTime newStartDate) async {
    await _repo.updateFutureStartDate(newStartDate: newStartDate, now: _now());
    _syncDownstream();
  }

  Future<void> pauseJourney(PauseReason reason) async {
    await _repo.pauseJourney(reason: reason, now: _now());
    _syncDownstream();
  }

  Future<void> resumeJourney({List<CommitmentDay>? updatedDays}) async {
    await _repo.resumeJourney(updatedDays: updatedDays, now: _now());
    _syncDownstream();
  }

  Future<void> extendJourney(DateTime revisedTargetDate) async {
    await _repo.extendJourney(
      revisedTargetDate: revisedTargetDate,
      now: _now(),
    );
    _syncDownstream();
  }

  Future<JourneyArchive> completeJourney({
    required CompletionOutcome outcome,
    required String proudAccomplishment,
    required String biggestLesson,
  }) async {
    final now = _now();
    final journeyName = state.openJourney?.name ?? 'their journey';
    final archive = await _repo.completeJourney(
      outcome: outcome,
      proudAccomplishment: proudAccomplishment,
      biggestLesson: biggestLesson,
      now: now,
    );
    _syncDownstream(latestCompleted: archive);

    final user = _ref.read(authControllerProvider).user;
    if (user != null) {
      await _ref
          .read(groupControllerProvider.notifier)
          .publishMilestone(
            user: user,
            type: FeedActivityType.journeyCompleted,
            message: '${user.firstName} finished "$journeyName".',
            now: now,
          );
    }
    return archive;
  }

  Future<JourneyArchive> cancelJourney({String? reason}) async {
    final archive = await _repo.cancelJourney(reason: reason, now: _now());
    _syncDownstream();
    return archive;
  }

  void acknowledgeMissedSession(String sessionId) {
    state = state.copyWith(dismissedMissedSessionId: sessionId);
  }

  Future<void> updateJourneyResource(LearningResource resource) async {
    await _repo.updateOpenJourneyResource(resource: resource, now: _now());
    _syncDownstream();
  }
}

final journeyWorkspaceProvider =
    StateNotifierProvider<
      JourneyWorkspaceController,
      ActiveJourneyWorkspaceState
    >((ref) => JourneyWorkspaceController(ref));
