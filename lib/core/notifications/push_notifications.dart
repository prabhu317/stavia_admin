import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:stavia_admin/core/api/api_token_services.dart';
import 'package:stavia_admin/core/api/dio_services.dart';
import 'package:stavia_admin/core/models/json_helpers.dart';
import 'package:stavia_admin/firebase_options.dart';

sealed class PushTarget {
  const PushTarget();

  static PushTarget? fromData(Map<String, dynamic> data) =>
      switch (toText(data['type'])) {
        'resident' => ResidentPushTarget(toInt(data['resident_id'])),
        'issue' => IssuePushTarget(toInt(data['issue_id'])),
        _ => null,
      };
}

class ResidentPushTarget extends PushTarget {
  const ResidentPushTarget(this.residentId);

  final int residentId;
}

class IssuePushTarget extends PushTarget {
  const IssuePushTarget(this.issueId);

  final int issueId;
}

class PushNotifications {
  static const _channel = AndroidNotificationChannel(
    'stavia_alerts',
    'Owner alerts',
    description: 'New residents waiting for approval and new issues.',
    importance: Importance.high,
  );

  static const _smallIcon = '@drawable/ic_stat_notification';
  static const _largeIcon = '@drawable/ic_notification_large';
  static const _brandGold = Color(0xFFD09D23);

  static final _localNotifications = FlutterLocalNotificationsPlugin();
  static final openRequested = ValueNotifier<PushTarget?>(null);
  static VoidCallback? onMessageReceived;
  static bool _isReady = false;
  static int _nextNotificationId = 0;

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static String get _devicesUrl => '${Api.apiUrl}/devices';

  static Future<void> initialize() async {
    if (!isSupported) {
      return;
    }
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_smallIcon),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _openPayload(response.payload),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);

      FirebaseMessaging.onMessage.listen(_showWhileAppIsOpen);
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        onMessageReceived?.call();
        _open(message.data);
      });
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh.listen(_saveToken);

      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        _open(initialMessage.data);
      }
      _isReady = true;
    } catch (e) {
      log('PushNotifications.initialize error: $e');
    }
  }

  static Future<void> registerDevice() async {
    if (!_isReady || !TokensManagement.isLoggedIn) {
      return;
    }
    try {
      await FirebaseMessaging.instance.requestPermission();
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _saveToken(token);
      }
    } catch (e) {
      log('PushNotifications.registerDevice error: $e');
    }
  }

  static Future<void> unregisterDevice() async {
    if (!_isReady || !TokensManagement.isLoggedIn) {
      return;
    }
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await DioServices.deleteJsonApi(
          url: _devicesUrl,
          body: {'token': token},
          retries: 0,
        );
      }
    } catch (e) {
      log('PushNotifications.unregisterDevice error: $e');
    }
  }

  static Future<void> forgetDevice() async {
    if (!_isReady) {
      return;
    }
    try {
      // ignore: deprecated_member_use
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      log('PushNotifications.forgetDevice error: $e');
    }
  }

  static Future<void> _saveToken(String token) async {
    if (!TokensManagement.isLoggedIn) {
      return;
    }
    await DioServices.postJsonApi(
      url: _devicesUrl,
      body: {'token': token, 'platform': Platform.operatingSystem},
    );
  }

  static void _open(Map<String, dynamic> data) =>
      openRequested.value = PushTarget.fromData(data);

  static void _openPayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      return;
    }
    final data = jsonDecode(payload);
    if (data is Map<String, dynamic>) {
      _open(data);
    }
  }

  static Future<void> _showWhileAppIsOpen(RemoteMessage message) async {
    onMessageReceived?.call();
    final notification = message.notification;
    if (notification == null) {
      return;
    }
    await _localNotifications.show(
      id: _nextNotificationId++,
      title: notification.title,
      body: notification.body,
      payload: jsonEncode(message.data),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: _smallIcon,
          color: _brandGold,
          largeIcon: const DrawableResourceAndroidBitmap(_largeIcon),
        ),
      ),
    );
  }
}
