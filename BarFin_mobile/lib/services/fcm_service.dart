import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../helpers/app_notification.dart';
import '../helpers/notification_badge.dart';
import '../screens/notification_screen.dart';

const _announcementChannelId = 'barfin_announcements';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class FcmService {
  FcmService._();

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: DarwinInitializationSettings(),
    );
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (_) =>
          unawaited(_openNotificationScreen()),
    );
    final localLaunchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    if (localLaunchDetails?.didNotificationLaunchApp ?? false) {
      unawaited(_openNotificationScreen());
    }

    final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _announcementChannelId,
        'Pengumuman BarFin',
        description: 'Notifikasi pengumuman dan pembaruan BarFin',
        importance: Importance.high,
      ),
    );

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    await FirebaseMessaging.instance.subscribeToTopic('all_users');

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((_) {
      unawaited(_openNotificationScreen());
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) unawaited(_openNotificationScreen());
  }

  static Future<void> _showForegroundNotification(
    RemoteMessage message,
  ) async {
    NotificationBadge.markAsUnread();
    final dataTitle = message.data['title'];
    final dataBody = message.data['message'];
    final title =
        message.notification?.title ?? (dataTitle is String ? dataTitle : null);
    final body =
        message.notification?.body ?? (dataBody is String ? dataBody : null);
    if (title == null || body == null) return;

    const androidDetails = AndroidNotificationDetails(
      _announcementChannelId,
      'Pengumuman BarFin',
      channelDescription: 'Notifikasi pengumuman dan pembaruan BarFin',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );
    const notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      notificationDetails,
    );
  }

  static Future<void> _openNotificationScreen() async {
    await NotificationBadge.markAsRead();
    await _pushNotificationScreen();
  }

  static Future<void> _pushNotificationScreen() async {
    var navigator = AppNotification.navigatorKey.currentState;
    while (navigator == null) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      navigator = AppNotification.navigatorKey.currentState;
    }
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationScreen(),
      ),
    );
  }
}
