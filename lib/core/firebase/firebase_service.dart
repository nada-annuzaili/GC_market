import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gcmarket/core/localization/app_text.dart';

/// Ø®Ø¯Ù…Ø© Firebase Ø§Ù„Ø´Ø§Ù…Ù„Ø©
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  // Analytics
  static FirebaseAnalytics get analytics => FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver get analyticsObserver =>
      FirebaseAnalyticsObserver(analytics: analytics);

  // Auth
  FirebaseAuth get auth => FirebaseAuth.instance;
  User? get currentUser => auth.currentUser;
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // Messaging
  FirebaseMessaging get messaging => FirebaseMessaging.instance;

  // Remote Config
  FirebaseRemoteConfig get remoteConfig => FirebaseRemoteConfig.instance;

  // Local Notifications
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();
  static const String _announcementsChannelId = 'announcements_channel';
  static const String _dailyChannelId = 'daily_reminder_channel';
  static const int _dailyReminderId = 9100;

  /// ØªÙ‡ÙŠØ¦Ø© Ø¬Ù…ÙŠØ¹ Ø®Ø¯Ù…Ø§Øª Firebase
  Future<void> initialize() async {
    await _safeInit('analytics', _initializeAnalytics);
    await _safeInit('crashlytics', _initializeCrashlytics);
    await _safeInit('messaging', _initializeMessaging);
    await _safeInit('remote_config', _initializeRemoteConfig);
    await _safeInit('local_notifications', _initializeLocalNotifications);
  }

  Future<void> _safeInit(String name, Future<void> Function() init) async {
    try {
      await init();
    } catch (e) {
      debugPrint('Firebase init step failed ($name): $e');
    }
  }

  /// ØªÙ‡ÙŠØ¦Ø© Analytics
  Future<void> _initializeAnalytics() async {
    await analytics.setAnalyticsCollectionEnabled(true);
    debugPrint('âœ… Firebase Analytics initialized');
  }

  /// ØªØ³Ø¬ÙŠÙ„ Ø­Ø¯Ø« ÙÙŠ Analytics
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    await analytics.logEvent(name: name, parameters: parameters);
  }

  /// ØªØ³Ø¬ÙŠÙ„ ØµÙØ­Ø© ÙÙŠ Analytics
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
    );
  }

  /// ØªÙ‡ÙŠØ¦Ø© Crashlytics
  Future<void> _initializeCrashlytics() async {
    if (!kDebugMode) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

      FlutterError.onError = (errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      debugPrint('âœ… Firebase Crashlytics initialized (Release mode)');
    } else {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
      debugPrint('â„¹ï¸ Firebase Crashlytics disabled (Debug mode)');
    }
  }

  /// ØªØ³Ø¬ÙŠÙ„ Ø®Ø·Ø£ ÙÙŠ Crashlytics
  Future<void> recordError(
      dynamic exception,
      StackTrace? stack, {
        String? reason,
        bool fatal = false,
      }) async {
    await FirebaseCrashlytics.instance.recordError(
      exception,
      stack,
      reason: reason,
      fatal: fatal,
    );
  }

  /// ØªÙ‡ÙŠØ¦Ø© Firebase Messaging
  Future<void> _initializeMessaging() async {
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: true,
    );

    debugPrint('ðŸ”” FCM Permission: ${settings.authorizationStatus}');

    try {
      final token = await messaging.getToken();
      debugPrint('FCM token: $token');
    } catch (e) {
      debugPrint('FCM token unavailable yet: $e');
    }

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('ðŸ“¨ Message opened app');
    });
  }

  /// Ù…Ø¹Ø§Ù„Ø¬Ø© Ø§Ù„Ø±Ø³Ø§Ø¦Ù„ ÙÙŠ Ø§Ù„Ø®Ù„ÙÙŠØ©
  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message,
      ) async {
    debugPrint('ðŸ“¨ Background message: ${message.messageId}');
  }

  /// Ù…Ø¹Ø§Ù„Ø¬Ø© Ø§Ù„Ø±Ø³Ø§Ø¦Ù„ ÙÙŠ Ø§Ù„Ù…Ù‚Ø¯Ù…Ø©
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('ðŸ“¨ Foreground message: ${message.notification?.title}');

    if (message.notification != null) {
      showLocalNotification(
        title: message.notification!.title ?? 'Gold & Currency',
        body: message.notification!.body ?? '',
      );
    }
  }

  /// ØªÙ‡ÙŠØ¦Ø© Remote Config
  Future<void> _initializeRemoteConfig() async {
    await remoteConfig.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 8),
      minimumFetchInterval: const Duration(hours: 1),
    ));

    await remoteConfig.setDefaults(const {
      'gold_api_enabled': true,
      'rates_api_enabled': true,
      'gold_ttl_minutes': 60,
      'gold_provider_override': '',
      'gold_providers_json':
      '[{"id":"twelvedata","enabled":true,"priority":1},'
          '{"id":"goldapi","enabled":true,"priority":2},'
          '{"id":"fmp","enabled":true,"priority":3},'
          '{"id":"alphavantage","enabled":true,"priority":4},'
          '{"id":"metalsdev","enabled":true,"priority":5}]',
      'ad_frequency': 3,
      'ad_interstitial_enabled': true,
      'ad_banner_enabled': true,
      'maintenance_mode': false,
      'latest_version': '1.0.0',
      'min_gold_alert_change': 5.0,
      'min_rate_alert_change': 2.0,
    });

    try {
      await remoteConfig.fetchAndActivate();
      debugPrint('Firebase Remote Config initialized');
    } catch (e) {
      debugPrint('Remote Config fetch skipped/offline: $e');
    }

    debugPrint('Ã°Å¸â€œÅ  Remote Config Values:');
    debugPrint('   - ad_frequency: ${getInt('ad_frequency')}');
    debugPrint('   - ad_interstitial_enabled: ${getBool('ad_interstitial_enabled')}');
    debugPrint('   - ad_banner_enabled: ${getBool('ad_banner_enabled')}');
    debugPrint('   - maintenance_mode: ${getBool('maintenance_mode')}');
  }
  /// Ø§Ù„Ø­ØµÙˆÙ„ Ø¹Ù„Ù‰ Ù‚ÙŠÙ…Ø© Ù…Ù† Remote Config
  bool getBool(String key) => remoteConfig.getBool(key);
  int getInt(String key) => remoteConfig.getInt(key);
  String getString(String key) => remoteConfig.getString(key);
  double getDouble(String key) => remoteConfig.getDouble(key);

  /// ØªÙ‡ÙŠØ¦Ø© Local Notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        // No deep-link routing needed. Tapping only opens app.
        debugPrint('ðŸ”” Notification tapped');
      },
    );

    final androidPlugin =
    _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _announcementsChannelId,
        'Announcements',
        description: 'Developer announcements and notices',
        importance: Importance.high,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _dailyChannelId,
        'Daily Reminder',
        description: 'Daily reminder notifications',
        importance: Importance.defaultImportance,
      ),
    );

    await _requestAndroidNotificationsPermission();
  }

  /// Ø¹Ø±Ø¶ Ø¥Ø´Ø¹Ø§Ø± Ù…Ø­Ù„ÙŠ
  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _announcementsChannelId,
      'Announcements',
      channelDescription: 'Developer announcements and notices',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().microsecondsSinceEpoch.remainder(1 << 31),
      title,
      body,
      details,
    );
  }

  Future<void> setDailyReminderEnabled(bool enabled) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('daily_reminder_enabled', enabled);

    if (!enabled) {
      await _localNotifications.cancel(_dailyReminderId);
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _dailyChannelId,
        'Daily Reminder',
        channelDescription: 'Daily reminder notifications',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/launcher_icon',
      ),
      iOS: DarwinNotificationDetails(),
    );

    final lang = await _resolveAppLanguageCode();
    final title = AppText.tr(lang, 'dailySummary');
    final body =
        '${AppText.tr(lang, 'goldPrices')} / ${AppText.tr(lang, 'exchangeRates')}';

    await _localNotifications.periodicallyShow(
      _dailyReminderId,
      title,
      body,
      RepeatInterval.daily,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelAllLocalNotifications() async {
    await _localNotifications.cancelAll();
  }

  Future<void> _requestAndroidNotificationsPermission() async {
    final androidImpl =
    _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidImpl == null) return;
    try {
      await (androidImpl as dynamic).requestNotificationsPermission();
    } catch (_) {
      try {
        await (androidImpl as dynamic).requestPermission();
      } catch (e) {
        debugPrint('â„¹ï¸ Android notifications permission method unavailable: $e');
      }
    }
  }

  Future<String> _resolveAppLanguageCode() async {
    final sp = await SharedPreferences.getInstance();
    final lang = (sp.getString('language_code') ?? 'en').trim().toLowerCase();
    final supported =
        AppText.supportedLanguages.any((e) => (e['code'] ?? '') == lang);
    return supported ? lang : 'en';
  }

  /// ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„ Ø¨Ø´ÙƒÙ„ Ù…Ø¬Ù‡ÙˆÙ„
  Future<User?> signInAnonymously() async {
    try {
      final result = await auth.signInAnonymously();
      debugPrint('âœ… Signed in anonymously: ${result.user?.uid}');
      return result.user;
    } catch (e, stack) {
      await recordError(e, stack, reason: 'Anonymous sign in failed');
      return null;
    }
  }

  /// ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„ Ø¨Ù€ Google
  Future<User?> signInWithGoogle() async {
    try {
      // TODO: ÙŠØªØ·Ù„Ø¨ Ø¥Ø¶Ø§ÙØ© google_sign_in package
      return null;
    } catch (e, stack) {
      await recordError(e, stack, reason: 'Google sign in failed');
      return null;
    }
  }

  /// ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø®Ø±ÙˆØ¬
  Future<void> signOut() async {
    await auth.signOut();
    debugPrint('âœ… Signed out');
  }

  /// Ø§Ù„Ø§Ø´ØªØ±Ø§Ùƒ ÙÙŠ Ù…ÙˆØ¶ÙˆØ¹ (Topic)
  Future<void> subscribeToTopic(String topic) async {
    await messaging.subscribeToTopic(topic);
    debugPrint('ðŸ“Œ Subscribed to topic: $topic');
  }

  /// Ø¥Ù„ØºØ§Ø¡ Ø§Ù„Ø§Ø´ØªØ±Ø§Ùƒ Ù…Ù† Ù…ÙˆØ¶ÙˆØ¹
  Future<void> unsubscribeFromTopic(String topic) async {
    await messaging.unsubscribeFromTopic(topic);
    debugPrint('ðŸ“Œ Unsubscribed from topic: $topic');
  }
}


