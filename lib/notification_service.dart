import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // Request notification permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint(
      'NOTIFICATION PERMISSION: ${settings.authorizationStatus}',
    );

    // Get FCM token
    final token = await _messaging.getToken();

    debugPrint('FCM TOKEN: $token');

    // Listen for token changes
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      debugPrint('NEW FCM TOKEN: $newToken');
    });

    // Listen for notifications while app is open
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('NOTIFICATION RECEIVED: ${message.notification?.title}');
      debugPrint('MESSAGE: ${message.notification?.body}');
    });

    // Listen when user taps a notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('NOTIFICATION OPENED: ${message.messageId}');
    });
  }
}