import 'dart:io';

import '../../domain/models/commitment_day.dart';
import '../../domain/models/journey.dart';
import '../../domain/models/sync_status.dart';
import 'finishx_api_client.dart';

/// Abstraction for remote cloud synchronisation.
abstract interface class RemoteSyncDataSource {
  bool get isConfigured;

  /// Attempts to push pending operations to a configured remote backend.
  Future<bool> pushOperations(List<PendingSyncOperation> operations);

  /// Creates the journey on the backend API (which also auto-assigns a real
  /// accountability group) and returns the created payload when online.
  Future<Map<String, dynamic>?> syncJourneyCreated(
    Journey journey,
    List<CommitmentDay> commitmentDays,
  );

  /// Fetches the authenticated user's dashboard snapshot (`GET /dashboard`)
  /// so signing into an account on any device hydrates that account's real data.
  Future<Map<String, dynamic>?> fetchDashboardSnapshot();

  /// Registers a Firebase Cloud Messaging device token with the backend.
  Future<bool> registerDeviceToken(String token);

  /// Notifies the backend when a user starts a focus session so cloud FCM
  /// mid-session check-ins can also track active sessions.
  Future<void> notifySessionStartedOnServer({
    required String journeyName,
    required int plannedMinutes,
  });

  /// Notifies the backend when a user ends their active focus session.
  Future<void> notifySessionEndedOnServer();
}

/// Production HTTP remote sync datasource for FinishX backend API.
class HttpRemoteSyncDataSource implements RemoteSyncDataSource {
  HttpRemoteSyncDataSource({required FinishXApiClient apiClient})
    : _api = apiClient;

  final FinishXApiClient _api;

  @override
  bool get isConfigured =>
      _api.baseUrl.isNotEmpty && _api.baseUrl.startsWith('http');

  @override
  Future<bool> pushOperations(List<PendingSyncOperation> operations) async {
    if (!isConfigured || operations.isEmpty || !_api.hasSessionTokens) {
      return false;
    }

    try {
      final payload = {
        'events': operations
            .map(
              (op) => {
                'id': op.id,
                'eventType': op.operation,
                'payload': {
                  'entityType': op.entityType,
                  'entityId': op.entityId,
                },
                'clientTimestamp': op.queuedAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
      };

      await _api.post('/sync/events', body: payload, authenticated: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>?> syncJourneyCreated(
    Journey journey,
    List<CommitmentDay> commitmentDays,
  ) async {
    if (!isConfigured || !_api.hasSessionTokens) return null;
    try {
      final categoryMap = <String, String>{
        'dataScience': 'DATA_SCIENCE',
        'softwareEngineering': 'SOFTWARE_ENGINEERING',
        'cybersecurity': 'CYBERSECURITY',
        'productManagement': 'PRODUCT_MANAGEMENT',
        'marketing': 'MARKETING',
        'entrepreneurship': 'ENTREPRENEURSHIP',
        'personalDevelopment': 'PERSONAL_DEVELOPMENT',
        'languages': 'LANGUAGES',
        'fitness': 'FITNESS',
        'other': 'OTHER',
      };
      final resourceMap = <String, String>{
        'udemy': 'UDEMY',
        'coursera': 'COURSERA',
        'youtube': 'YOUTUBE',
        'book': 'BOOK',
        'coachOrMentor': 'COACH_OR_MENTOR',
        'personalStudyPlan': 'PERSONAL_STUDY_PLAN',
        'other': 'OTHER',
      };

      final res = await _api.post(
        '/journeys',
        body: {
          'name': journey.name,
          'category': categoryMap[journey.category.name] ?? 'OTHER',
          'resourceType': resourceMap[journey.resource.type.name] ?? 'OTHER',
          if (journey.resource.name != null)
            'resourceName': journey.resource.name,
          if (journey.resource.url != null && journey.resource.url!.isNotEmpty)
            'resourceUrl': journey.resource.url,
          'startDate': journey.startDate.toUtc().toIso8601String(),
          'targetCompletionDate': journey.targetCompletionDate
              .toUtc()
              .toIso8601String(),
          if (commitmentDays.isNotEmpty)
            'schedule': {
              'sessionDurationMinutes': commitmentDays.first.durationMinutes,
              'days': commitmentDays
                  .map(
                    (d) => {
                      'weekday': d.weekday,
                      'startHour': d.startHour,
                      'startMinute': d.startMinute,
                      'endHour': d.endHour,
                      'endMinute': d.endMinute,
                      'durationMinutes': d.durationMinutes,
                    },
                  )
                  .toList(),
            },
        },
        authenticated: true,
      );
      return res['data'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> fetchDashboardSnapshot() async {
    if (!isConfigured || !_api.hasSessionTokens) return null;
    try {
      final res = await _api.get('/dashboard', authenticated: true);
      return res['data'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> registerDeviceToken(String token) async {
    if (!isConfigured || !_api.hasSessionTokens || token.trim().isEmpty) {
      return false;
    }
    try {
      final platform = Platform.isIOS
          ? 'IOS'
          : (Platform.isAndroid ? 'ANDROID' : 'WEB');
      await _api.post(
        '/notifications/devices',
        body: {'token': token.trim(), 'platform': platform},
        authenticated: true,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> notifySessionStartedOnServer({
    required String journeyName,
    required int plannedMinutes,
  }) async {
    if (!isConfigured || !_api.hasSessionTokens) return;
    try {
      await _api.post(
        '/sessions/active/start',
        body: {
          'journeyName': journeyName,
          'plannedMinutes': plannedMinutes,
        },
        authenticated: true,
      );
    } catch (_) {}
  }

  @override
  Future<void> notifySessionEndedOnServer() async {
    if (!isConfigured || !_api.hasSessionTokens) return;
    try {
      await _api.post('/sessions/active/end', authenticated: true);
    } catch (_) {}
  }
}

/// Default implementation used in offline unit tests.
class UnconfiguredRemoteSyncDataSource implements RemoteSyncDataSource {
  const UnconfiguredRemoteSyncDataSource();

  @override
  bool get isConfigured => false;

  @override
  Future<bool> pushOperations(List<PendingSyncOperation> operations) async {
    return false;
  }

  @override
  Future<Map<String, dynamic>?> syncJourneyCreated(
    Journey journey,
    List<CommitmentDay> commitmentDays,
  ) async => null;

  @override
  Future<Map<String, dynamic>?> fetchDashboardSnapshot() async => null;

  @override
  Future<bool> registerDeviceToken(String token) async => false;

  @override
  Future<void> notifySessionStartedOnServer({
    required String journeyName,
    required int plannedMinutes,
  }) async {}

  @override
  Future<void> notifySessionEndedOnServer() async {}
}
