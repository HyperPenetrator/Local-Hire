import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';

/// Notification service for handling FCM tokens and push notifications
class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get the current FCM token, requesting permission if needed
  Future<String?> getToken({required bool askPermission}) async {
    if (askPermission) {
      await _requestPermission();
    }

    final token = await _messaging.getToken();

    final user = _auth.currentUser;
    if (token != null && user != null) {
      await _saveFcmToken(token);
    }

    return token;
  }

  /// Request notification permission (Android 13+)
  Future<void> _requestPermission() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Save FCM token to user document in Firestore
  Future<void> _saveFcmToken(String token) async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'fcmToken': token,
      });
    }
  }

  /// Subscribe to FCM token changes
  Stream<String?> tokenStream({required bool askPermission}) async* {
    final initial = await getToken(askPermission: askPermission);
    if (initial != null) yield initial;

    await for (final token in _messaging.onTokenRefresh) {
      if (token != null) {
        await _saveFcmToken(token);
      }
      yield token;
    }
  }

  /// Handle foreground message
  void setupForegroundPlatformMessages(
    Function(RemoteMessage) onMessage,
  ) {
    FirebaseMessaging.onMessage.listen(onMessage);
  }

  /// Handle background/tapped message
  void setupBackgroundPlatformMessages(
    Function(RemoteMessage?) onMessage,
    GoRouter router,
  ) async {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message, router);
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage, router);
    }
  }

  /// Handle notification tap - open the right booking
  Future<void> _handleNotificationTap(
    RemoteMessage message,
    GoRouter router,
  ) async {
    final data = message.data;
    final bookingId = data['bookingId'] as String?;
    final event = data['event'] as String?;

    if (bookingId != null) {
      router.pushNamed(AppRoutes.artistRequests);
    }
  }

  /// Call the push notification Worker after a booking write has synced
  /// Retries with backoff: 5s, 15s, 60s, 5min (max 5 attempts)
  Future<void> notifyWorker({
    required String bookingId,
    required String event,
    required String workerUrl,
    required GoRouter router,
    required WidgetRef ref,
  }) async {
    const maxAttempts = 5;
    final backoffIntervals = [5000, 15000, 60000, 300000]; // 5s, 15s, 60s, 5min

    final user = _auth.currentUser;
    if (user == null) return;

    final token = await user.getIdToken();
    if (token == null) return;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        // Check if Firestore write has synced (hasPendingWrites == false)
        // This should be checked by the caller before calling this method
        await _callWorker(workerUrl, token, bookingId, event);
        return; // Success - exit early
      } catch (_) {
        if (attempt == maxAttempts) {
          // Give up silently after max attempts
          return;
        }

        // Wait before retrying
        final delay = backoffIntervals[attempt - 1];
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }

  /// Actually call the Worker HTTP endpoint
  Future<void> _callWorker(
    String workerUrl,
    String idToken,
    String bookingId,
    String event,
  ) async {
    final response = await http.post(
      Uri.parse(workerUrl),
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'bookingId': bookingId,
        'event': event,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Worker returned ${response.statusCode}');
    }
  }
}

/// Riverpod provider for the notification service
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});