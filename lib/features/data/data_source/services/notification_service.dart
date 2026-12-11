import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

Map<String, dynamic>? chatArgumentsFromNotification(Map<String, dynamic> data) {
  final orderId = data['orderId'];
  if (orderId is! String || orderId.trim().isEmpty) return null;
  String? stringValue(String key) =>
      data[key] is String ? data[key] as String : null;
  return {
    'orderId': orderId,
    'orderDisplayId': stringValue('orderDisplayId') ??
        (orderId.length <= 5 ? orderId : orderId.substring(0, 5)),
    'deliveryPartnerName': stringValue('sellerName') ?? 'Seller',
    'orderStatus': stringValue('orderStatus') ?? 'active',
    for (final key in ['productId', 'productName', 'productImage', 'sellerId'])
      key: stringValue(key),
  };
}

/// Singleton service orchestrating push notifications, local alerts, and Firebase Cloud Messaging logic.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null) {
          _handleNotificationClick(response.payload!, navigatorKey);
        }
      },
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showLocalNotification(message);
        _saveNotificationToFirestore(
          title: message.notification!.title ?? 'New Notification',
          body: message.notification!.body ?? '',
          type: message.data['type'] ?? 'general',
          referenceId: message.data['chatId'] ?? message.data['orderId'],
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessage(message, navigatorKey);
    });
  }

  Future<void> checkInitialMessage(
      GlobalKey<NavigatorState> navigatorKey) async {
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage, navigatorKey);
    }
  }

  Future<String?> getDeviceToken() async {
    return await _firebaseMessaging.getToken();
  }

  /// Shows a local notification in the phone's system notification bar.
  /// Can be called from data sources or blocs to trigger notifications
  /// without depending on FCM push messages.
  Future<void> showNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: '@mipmap/ic_launcher',
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: data != null ? jsonEncode(data) : null,
    );
  }

  void _showLocalNotification(RemoteMessage message) {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    _localNotifications.show(
      message.notification.hashCode,
      message.notification?.title,
      message.notification?.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: '@mipmap/ic_launcher',
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handleMessage(
      RemoteMessage message, GlobalKey<NavigatorState> navigatorKey) {
    _handleNotificationClick(jsonEncode(message.data), navigatorKey);
  }

  void _handleNotificationClick(
      String payload, GlobalKey<NavigatorState> navigatorKey) {
    try {
      final args = chatArgumentsFromNotification(
          jsonDecode(payload) as Map<String, dynamic>);
      if (args != null) {
        navigatorKey.currentState?.pushNamed(AppRoutes.chat, arguments: args);
      }
    } catch (_) {}
  }

  Future<void> _saveNotificationToFirestore({
    required String title,
    required String body,
    required String type,
    String? referenceId,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('notifications')
            .add({
          'title': title,
          'body': body,
          'timestamp': FieldValue.serverTimestamp(),
          'isRead': false,
          'type': type,
          'referenceId': referenceId,
        });
      }
    } catch (_) {}
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}
