import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/id_generator.dart';
import '../../data/datasources/local_storage_datasource.dart';
import '../../data/datasources/remote_sync_datasource.dart';
import '../../domain/models/app_notification.dart';

/// Top-level background FCM handler required by firebase_messaging.
@pragma('vm:entry-point')
Future<void> finishXFirebaseBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // Gracefully ignore if platform has no Firebase config
  }
}

/// Manages Firebase Cloud Messaging initialization, Android/iOS permission
/// requests, FCM token caching, and backend registration (`POST /notifications/devices`).
class PushNotificationService {
  PushNotificationService({
    required LocalStorageDataSource storage,
    required RemoteSyncDataSource remoteSync,
  }) : _storage = storage,
       _remoteSync = remoteSync;

  final LocalStorageDataSource _storage;
  final RemoteSyncDataSource _remoteSync;

  static bool _firebaseInitialized = false;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;

  /// Initializes Firebase on supported mobile platforms (Android / iOS).
  static Future<bool> initializeFirebase() async {
    if (_firebaseInitialized) return true;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return false;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(finishXFirebaseBackgroundHandler);
      _firebaseInitialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Requests notification permission, fetches the device FCM token, caches it
  /// locally, and registers it with the FinishX Render backend when signed in.
  Future<String?> initAndSyncToken() async {
    final ready = await initializeFirebase();
    if (!ready) {
      final cached = _storage.readString(
        LocalStorageDataSource.keyFcmDeviceToken,
      );
      if (cached != null && cached.isNotEmpty) {
        await _remoteSync.registerDeviceToken(cached);
      }
      return cached;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _storage.writeString(
          LocalStorageDataSource.keyFcmDeviceToken,
          token,
        );
        await _remoteSync.registerDeviceToken(token);
      }

      // ignore: deprecated_member_use
      _tokenRefreshSub ??= messaging.onTokenRefresh.listen((newToken) async {
        if (newToken.isEmpty) return;
        await _storage.writeString(
          LocalStorageDataSource.keyFcmDeviceToken,
          newToken,
        );
        await _remoteSync.registerDeviceToken(newToken);
      });

      _foregroundMessageSub ??= FirebaseMessaging.onMessage.listen((
        RemoteMessage msg,
      ) async {
        final title = msg.notification?.title ?? 'FinishX';
        final body = msg.notification?.body ?? '';
        if (body.isEmpty) return;
        final route = msg.data['route'] as String?;
        final existing = _storage
            .readList(LocalStorageDataSource.keyNotifications)
            .map(AppNotification.fromJson)
            .toList();
        final updated = [
          AppNotification(
            id: IdGenerator.next('ntf'),
            title: title,
            body: body,
            createdAt: DateTime.now(),
            actionRoute: route,
          ),
          ...existing,
        ].take(40).toList();
        await _storage.writeList(
          LocalStorageDataSource.keyNotifications,
          updated.map((n) => n.toJson()).toList(),
        );
      });

      return token;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    _foregroundMessageSub?.cancel();
    _foregroundMessageSub = null;
  }
}
