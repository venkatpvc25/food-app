import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../logging/app_logger.dart';
import '../network/api_client.dart';
import '../storage/token_storage.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class PushNotificationService {
  PushNotificationService({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;
  bool _initialized = false;
  Future<void>? _initializationFuture;

  Future<void> initialize({
    required ValueChanged<Map<String, dynamic>> onNotificationTap,
    required VoidCallback onForegroundMessage,
  }) async {
    if (_initialized) {
      return _initializationFuture;
    }
    _initialized = true;
    _initializationFuture = _initialize(
      onNotificationTap: onNotificationTap,
      onForegroundMessage: onForegroundMessage,
    );
    return _initializationFuture;
  }

  Future<void> _initialize({
    required ValueChanged<Map<String, dynamic>> onNotificationTap,
    required VoidCallback onForegroundMessage,
  }) async {
    try {
      await Firebase.initializeApp();
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await FirebaseMessaging.instance.requestPermission();
      FirebaseMessaging.onMessage.listen((message) {
        AppLogger.info(
          'Foreground push received ${message.messageId ?? ''}',
          name: 'push.notifications',
        );
        onForegroundMessage();
      });
      FirebaseMessaging.onMessageOpenedApp.listen(
        (message) => onNotificationTap(message.data),
      );
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) {
        onNotificationTap(initialMessage.data);
      }
      FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
        await _registerToken(token);
      });
      AppLogger.info(
        'Firebase push notifications initialized',
        name: 'push.notifications',
      );
    } catch (error) {
      AppLogger.error(
        'Firebase push initialization skipped',
        name: 'push.notifications',
        error: error,
      );
    }
  }

  Future<void> registerCurrentDeviceToken() async {
    try {
      await _waitForInitialization();
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      final token = await FirebaseMessaging.instance.getToken();
      await _registerToken(token);
    } catch (error) {
      AppLogger.error(
        'FCM token registration skipped',
        name: 'push.notifications',
        error: error,
      );
    }
  }

  Future<void> deleteCurrentDeviceToken() async {
    try {
      await _waitForInitialization();
      final token =
          _tokenStorage.fcmDeviceToken ??
          await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        return;
      }
      await _apiClient.delete(
        '/notifications/device-tokens',
        data: {'token': token, 'platform': _platform},
      );
      await _tokenStorage.clearFcmDeviceToken();
      AppLogger.info(
        'FCM token deleted from backend',
        name: 'push.notifications',
      );
    } catch (error) {
      AppLogger.error(
        'FCM token deletion failed',
        name: 'push.notifications',
        error: error,
      );
    }
  }

  Future<void> _registerToken(String? token) async {
    if (token == null || token.isEmpty || _tokenStorage.accessToken == null) {
      AppLogger.info(
        'FCM token registration skipped because token or session is missing',
        name: 'push.notifications',
      );
      return;
    }
    await _apiClient.post(
      '/notifications/device-tokens',
      data: {'token': token, 'platform': _platform},
    );
    await _tokenStorage.saveFcmDeviceToken(token);
    AppLogger.info(
      'FCM token registered with backend',
      name: 'push.notifications',
    );
  }

  Future<void> _waitForInitialization() async {
    final initialization = _initializationFuture;
    if (initialization != null) {
      await initialization;
      return;
    }
    await Firebase.initializeApp();
    await FirebaseMessaging.instance.requestPermission();
  }

  String get _platform {
    if (kIsWeb) {
      return 'web';
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }
}
