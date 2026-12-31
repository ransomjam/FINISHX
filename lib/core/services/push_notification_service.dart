import 'dart:async';
import 'dart:ui' show Color;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/utils/id_generator.dart';
import '../../data/datasources/local_storage_datasource.dart';
import '../../data/datasources/remote_sync_datasource.dart';
import '../../domain/models/app_notification.dart';

const String kFinishXAndroidChannelId = 'finishx_high_importance';
const String kFinishXAndroidChannelName = 'FinishX Focus & Reminders';
const String kFinishXAndroidChannelDescription =
    'High-priority session start alerts, mid-session motivation, and group updates.';

const String kFinishXOngoingFocusChannelId = 'finishx_ongoing_focus';
const String kFinishXOngoingFocusChannelName = 'Active Focus Session';
const String kFinishXOngoingFocusChannelDescription =
    'Persistent live focus timer in your notification bar while a session is running.';

const int _kSessionStartedId = 4100;
const int _kSessionCheckIn1Id = 4101;
const int _kSessionCheckIn2Id = 4102;
const int _kSessionCheckIn3Id = 4103;
const int _kSessionCompletedId = 4104;
const int _kOngoingFocusId = 4199;
const int _kCatchUpReminder1Id = 4201;
const int _kCatchUpReminder2Id = 4202;
const int _kCatchUpReminder3Id = 4203;
const Color _kFinishXNotificationColor = Color(0xFF153B35);

/// Top-level background FCM handler required by firebase_messaging.
@pragma('vm:entry-point')
Future<void> finishXFirebaseBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    // If the FCM payload is data-only (no notification block), render it via
    // local notifications so it still appears in the Android notification tray.
    if (message.notification == null && message.data.isNotEmpty) {
      final title = message.data['title'] as String?;
      final body = message.data['body'] as String?;
      if (title != null && body != null && body.isNotEmpty) {
        final plugin = FlutterLocalNotificationsPlugin();
        await plugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('@drawable/ic_stat_finishx'),
          ),
        );
        await plugin.show(
          DateTime.now().millisecondsSinceEpoch.remainder(100000),
          title,
          body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              kFinishXAndroidChannelId,
              kFinishXAndroidChannelName,
              channelDescription: kFinishXAndroidChannelDescription,
              icon: '@drawable/ic_stat_finishx',
              color: _kFinishXNotificationColor,
              importance: Importance.max,
              priority: Priority.max,
              playSound: true,
              enableVibration: true,
            ),
          ),
        );
      }
    }
  } catch (_) {
    // Gracefully ignore if platform has no Firebase config
  }
}

/// Manages Firebase Cloud Messaging + native Android/iOS system tray push
/// notifications (including creating the high-importance Android channel so
/// heads-up banners, sound, and vibration work in both foreground & background).
class PushNotificationService {
  PushNotificationService({
    required LocalStorageDataSource storage,
    required RemoteSyncDataSource remoteSync,
  }) : _storage = storage,
       _remoteSync = remoteSync;

  final LocalStorageDataSource _storage;
  final RemoteSyncDataSource _remoteSync;

  static bool _firebaseInitialized = false;
  static bool _localNotificationsInitialized = false;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Hook registered by [appRouterProvider] so tapping the ongoing focus
  /// notification bar widget opens the live Focus Mode gauge directly.
  static void Function(String payload)? onNotificationTap;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;

  static bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Initializes the native OS notification plugin and registers the
  /// high-importance Android channel `finishx_high_importance` plus the
  /// persistent ongoing focus timer channel `finishx_ongoing_focus`.
  static Future<bool> initializeLocalNotifications() async {
    if (_localNotificationsInitialized) return true;
    if (!_isMobilePlatform) return false;

    try {
      tzdata.initializeTimeZones();
      const androidInit = AndroidInitializationSettings(
        '@drawable/ic_stat_finishx',
      );
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _localNotifications.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            onNotificationTap?.call(payload);
          }
        },
      );

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            kFinishXAndroidChannelId,
            kFinishXAndroidChannelName,
            description: kFinishXAndroidChannelDescription,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            showBadge: true,
          ),
        );
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            kFinishXOngoingFocusChannelId,
            kFinishXOngoingFocusChannelName,
            description: kFinishXOngoingFocusChannelDescription,
            importance: Importance.low,
            playSound: false,
            enableVibration: false,
            showBadge: false,
          ),
        );
        await androidPlugin?.requestNotificationsPermission();
      }

      _localNotificationsInitialized = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Initializes Firebase + Android notification channel on supported mobile platforms.
  static Future<bool> initializeFirebase() async {
    await initializeLocalNotifications();
    if (_firebaseInitialized) return true;
    if (!_isMobilePlatform) return false;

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

  NotificationDetails get _highPriorityDetails => const NotificationDetails(
    android: AndroidNotificationDetails(
      kFinishXAndroidChannelId,
      kFinishXAndroidChannelName,
      channelDescription: kFinishXAndroidChannelDescription,
      icon: '@drawable/ic_stat_finishx',
      color: _kFinishXNotificationColor,
      importance: Importance.max,
      priority: Priority.max,
      ticker: 'FinishX',
      playSound: true,
      enableVibration: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.reminder,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  /// Displays a real OS system tray push notification (heads-up banner + sound + vibration).
  Future<void> showSystemPushNotification({
    required String title,
    required String body,
    int? id,
    String? payload,
  }) async {
    if (!_isMobilePlatform) return;
    final ready = await initializeLocalNotifications();
    if (!ready) return;
    try {
      await _localNotifications.show(
        id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        _highPriorityDetails,
        payload: payload,
      );
    } catch (_) {}
  }

  /// Shows a persistent, ongoing notification in the Android notification bar
  /// (like a music player) with a live native countdown chronometer.
  Future<void> showOngoingFocusNotification({
    required String journeyName,
    required DateTime endsAt,
  }) async {
    if (!_isMobilePlatform) return;
    final ready = await initializeLocalNotifications();
    if (!ready) return;

    try {
      final androidDetails = AndroidNotificationDetails(
        kFinishXOngoingFocusChannelId,
        kFinishXOngoingFocusChannelName,
        channelDescription: kFinishXOngoingFocusChannelDescription,
        icon: '@drawable/ic_stat_finishx',
        color: _kFinishXNotificationColor,
        colorized: true,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        playSound: false,
        enableVibration: false,
        showWhen: true,
        when: endsAt.millisecondsSinceEpoch,
        usesChronometer: true,
        chronometerCountDown: true,
        subText: 'Focusing',
        visibility: NotificationVisibility.public,
        category: AndroidNotificationCategory.progress,
      );
      await _localNotifications.show(
        _kOngoingFocusId,
        journeyName,
        'Focus session in progress · Tap to view',
        NotificationDetails(android: androidDetails),
        payload: '/focus',
      );
    } catch (_) {}
  }

  /// Removes the persistent ongoing Focus notification from the notification bar.
  Future<void> cancelOngoingFocusNotification() async {
    if (!_isMobilePlatform || !_localNotificationsInitialized) return;
    try {
      await _localNotifications.cancel(_kOngoingFocusId);
    } catch (_) {}
  }

  /// Fires an immediate OS push notification when a user starts a session,
  /// pins the live ongoing Focus timer in the notification bar, AND
  /// schedules real mid-session check-in & motivation OS push notifications.
  Future<void> notifySessionStarted({
    required String journeyName,
    required int plannedMinutes,
  }) async {
    if (!_isMobilePlatform) return;
    final ready = await initializeLocalNotifications();
    if (!ready) return;

    // 1. Immediate system push notification confirming session start
    await showSystemPushNotification(
      id: _kSessionStartedId,
      title: 'Session Started',
      body: 'You started "$journeyName". Stay locked in — one session at a time.',
      payload: '/focus',
    );

    // 1b. Persistent ongoing Focus timer in the Android notification bar
    await showOngoingFocusNotification(
      journeyName: journeyName,
      endsAt: DateTime.now().add(Duration(minutes: plannedMinutes.clamp(5, 240))),
    );

    // 2. Schedule mid-session check-in & motivation OS push notifications
    try {
      await cancelSessionCheckIns();
      final now = tz.TZDateTime.now(tz.local);
      final duration = plannedMinutes.clamp(15, 180);

      final checkIn1Mins = (duration * 0.25).round().clamp(5, 15);
      final checkIn2Mins = (duration * 0.55).round().clamp(12, 35);
      final checkIn3Mins = (duration - 5).clamp(checkIn2Mins + 3, 175);

      await _localNotifications.zonedSchedule(
        _kSessionCheckIn1Id,
        'How is your session going?',
        'Checking in on "$journeyName". Keep your momentum going!',
        now.add(Duration(minutes: checkIn1Mins)),
        _highPriorityDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/focus',
      );

      await _localNotifications.zonedSchedule(
        _kSessionCheckIn2Id,
        'You\'re doing great!',
        'Halfway through "$journeyName". Stay focused and finish strong.',
        now.add(Duration(minutes: checkIn2Mins)),
        _highPriorityDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/focus',
      );

      await _localNotifications.zonedSchedule(
        _kSessionCheckIn3Id,
        'Final stretch!',
        'Almost done with "$journeyName". Wrap up strong and end your session.',
        now.add(Duration(minutes: checkIn3Mins)),
        _highPriorityDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/focus',
      );
    } catch (_) {}
  }

  /// Cancels any pending mid-session check-ins & ongoing focus notification,
  /// and sends a completion push.
  Future<void> notifySessionCompleted({required String journeyName}) async {
    await cancelOngoingFocusNotification();
    await cancelSessionCheckIns();
    await showSystemPushNotification(
      id: _kSessionCompletedId,
      title: 'Session Complete!',
      body: 'Great job finishing your session on "$journeyName".',
      payload: '/home',
    );
  }

  Future<void> cancelSessionCheckIns() async {
    if (!_isMobilePlatform || !_localNotificationsInitialized) return;
    try {
      await _localNotifications.cancel(_kSessionCheckIn1Id);
      await _localNotifications.cancel(_kSessionCheckIn2Id);
      await _localNotifications.cancel(_kSessionCheckIn3Id);
    } catch (_) {}
  }

  /// Schedules up to 3 supportive catch-up push reminders between [now] and
  /// [nextSessionStart] whenever a user misses a session.
  Future<void> scheduleMissedSessionCatchUpReminders({
    required String journeyName,
    required DateTime now,
    DateTime? nextSessionStart,
  }) async {
    if (!_isMobilePlatform) return;
    final ready = await initializeLocalNotifications();
    if (!ready) return;

    try {
      await cancelMissedSessionCatchUpReminders();
      final tzNow = tz.TZDateTime.now(tz.local);
      final gapMinutes = nextSessionStart != null
          ? nextSessionStart.difference(now).inMinutes
          : 24 * 60;

      if (gapMinutes < 30) return;

      // Space 3 supportive nudges cleanly before the next scheduled session
      final offsets = <int>[
        (gapMinutes * 0.15).round().clamp(15, 120),
        (gapMinutes * 0.50).round().clamp(60, 12 * 60),
        (gapMinutes - 90).clamp(90, 24 * 60),
      ];

      final messages = <(int id, int offsetMins, String title, String body)>[
        (
          _kCatchUpReminder1Id,
          offsets[0],
          'Quick catch-up available',
          'Missed your "$journeyName" session? Tap Catch Up Now whenever you have a moment.',
        ),
        (
          _kCatchUpReminder2Id,
          offsets[1],
          'Keep your streak alive',
          'You still have time to catch up on "$journeyName" before your next scheduled session.',
        ),
        (
          _kCatchUpReminder3Id,
          offsets[2],
          'Last catch-up window',
          'Your next "$journeyName" session is coming up soon — squeeze in a quick catch-up first!',
        ),
      ];

      int lastScheduledMin = 0;
      for (final m in messages) {
        if (m.$2 <= lastScheduledMin + 15 || m.$2 >= gapMinutes - 10) {
          continue;
        }
        lastScheduledMin = m.$2;
        await _localNotifications.zonedSchedule(
          m.$1,
          m.$3,
          m.$4,
          tzNow.add(Duration(minutes: m.$2)),
          _highPriorityDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: '/home',
        );
      }
    } catch (_) {}
  }

  Future<void> cancelMissedSessionCatchUpReminders() async {
    if (!_isMobilePlatform || !_localNotificationsInitialized) return;
    try {
      await _localNotifications.cancel(_kCatchUpReminder1Id);
      await _localNotifications.cancel(_kCatchUpReminder2Id);
      await _localNotifications.cancel(_kCatchUpReminder3Id);
    } catch (_) {}
  }

  /// Requests notification permissions, creates the high-importance Android
  /// channel, fetches & syncs the FCM token, and displays EVERY foreground FCM
  /// message as a real Android system tray push notification.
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
        final title =
            msg.notification?.title ??
            (msg.data['title'] as String?) ??
            'FinishX';
        final body =
            msg.notification?.body ?? (msg.data['body'] as String?) ?? '';
        if (body.isEmpty) return;
        final route = msg.data['route'] as String?;

        // 1. Show as a REAL Android/iOS OS system tray push notification (heads-up banner + sound)
        await showSystemPushNotification(
          title: title,
          body: body,
          payload: route,
        );

        // 2. Also persist to local notification history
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
