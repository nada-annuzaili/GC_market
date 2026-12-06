// path: lib/features/settings/settings_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;

import '../../core/firestore/firestore_service.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/local/local_prefs.dart';
import '../../core/localization/app_text.dart';

class SettingsProvider extends ChangeNotifier {
  final List<Map<String, String>> currencies = const [
    {'code': 'USD', 'name': 'US Dollar', 'flag': '🇺🇸'},
    {'code': 'EUR', 'name': 'Euro', 'flag': '🇪🇺'},
    {'code': 'GBP', 'name': 'British Pound', 'flag': '🇬🇧'},
    {'code': 'JPY', 'name': 'Japanese Yen', 'flag': '🇯🇵'},
    {'code': 'CNY', 'name': 'Chinese Yuan', 'flag': '🇨🇳'},
    {'code': 'INR', 'name': 'Indian Rupee', 'flag': '🇮🇳'},
    {'code': 'AED', 'name': 'UAE Dirham', 'flag': '🇦🇪'},
    {'code': 'SAR', 'name': 'Saudi Riyal', 'flag': '🇸🇦'},
    {'code': 'KWD', 'name': 'Kuwaiti Dinar', 'flag': '🇰🇼'},
    {'code': 'QAR', 'name': 'Qatari Riyal', 'flag': '🇶🇦'},
    {'code': 'BHD', 'name': 'Bahraini Dinar', 'flag': '🇧🇭'},
    {'code': 'OMR', 'name': 'Omani Rial', 'flag': '🇴🇲'},
    {'code': 'JOD', 'name': 'Jordanian Dinar', 'flag': '🇯🇴'},
    {'code': 'EGP', 'name': 'Egyptian Pound', 'flag': '🇪🇬'},
    {'code': 'TRY', 'name': 'Turkish Lira', 'flag': '🇹🇷'},
    {'code': 'YER', 'name': 'Yemeni Rial', 'flag': '🇾🇪'},
  ];

  String baseCurrency = 'USD';
  bool autoUpdate = true; // تحديث داخل التطبيق فقط (ليس بالخلفية)
  bool offlineCache = true;
  bool darkMode = false;

  // ✅ إشعارات رسائل (FCM topics) + تذكير يومي محلي
  bool pushNotifications = true;
  bool dailyReminderEnabled = false;

  String languageCode = 'en';
  String ratesSource = 'global';
  bool isLoading = false;

  Timer? _autoUpdateTimer;
  static const Duration _autoUpdateInterval = Duration(minutes: 10);

  VoidCallback? onAutoRefreshRates;
  VoidCallback? onAutoRefreshGold;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();

    try {
      await _loadFromPrefs();
      await loadFromFirestore();
      _applyAutoUpdate();
      unawaited(_applyNotifications());
    } catch (e) {
      debugPrint('❌ Error initializing settings: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _applyAutoUpdate() {
    _autoUpdateTimer?.cancel();
    if (autoUpdate) {
      onAutoRefreshRates?.call();
      onAutoRefreshGold?.call();
      _autoUpdateTimer = Timer.periodic(_autoUpdateInterval, (_) {
        onAutoRefreshRates?.call();
        onAutoRefreshGold?.call();
        debugPrint('⏱ Auto-update triggered (in-app timer)');
      });
    }
  }

  Future<void> _applyNotifications() async {
    // ✅ Daily reminder local
    await FirebaseService.instance.setDailyReminderEnabled(dailyReminderEnabled);

    // ✅ Push topics (اختياري)
    try {
      if (pushNotifications) {
        await FirebaseService.instance.subscribeToTopic('app_announcements');
      } else {
        await FirebaseService.instance.unsubscribeFromTopic('app_announcements');
      }
    } catch (e) {
      debugPrint('❌ Notification topic error: $e');
    }
  }

  String _getDeviceLanguage() {
    final deviceLocale = ui.PlatformDispatcher.instance.locale.languageCode;
    final isValid =
    AppText.supportedLanguages.any((lang) => lang['code'] == deviceLocale);
    return isValid ? deviceLocale : 'en';
  }

  bool _isSupportedCurrency(String code) {
    final c = code.trim().toUpperCase();
    return currencies.any((e) => (e['code'] ?? '').toUpperCase() == c);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    baseCurrency = prefs.getString('base_currency') ?? 'USD';
    ratesSource = prefs.getString('rates_source') ?? 'global';
    darkMode = prefs.getBool('dark_mode') ?? false;
    autoUpdate = prefs.getBool('auto_update') ?? true;
    offlineCache = prefs.getBool('offline_cache') ?? true;
    pushNotifications = prefs.getBool('push_notifications') ?? true;

    // ✅ Daily reminder
    dailyReminderEnabled = prefs.getBool('daily_reminder_enabled') ?? false;

    final savedLang = prefs.getString('language_code');
    if (savedLang == null) {
      languageCode = _getDeviceLanguage();
    } else {
      languageCode = savedLang;
    }

    if (!_isSupportedCurrency(baseCurrency)) baseCurrency = 'USD';
  }

  Future<void> _saveToPrefs() async {
    await LocalPrefs.saveSettings(
      baseCurrency: baseCurrency,
      autoUpdate: autoUpdate,
      offlineCache: offlineCache,
      darkMode: darkMode,
      languageCode: languageCode,
      ratesSource: ratesSource,
      pushNotifications: pushNotifications,
      dailyReminderEnabled: dailyReminderEnabled,
    );
  }

  Future<void> loadFromFirestore() async {
    try {
      final data = await FirestoreService.instance.loadSettings();
      if (data == null) return;

      baseCurrency = (data['baseCurrency'] as String?) ?? baseCurrency;
      autoUpdate = (data['autoUpdate'] as bool?) ?? autoUpdate;
      offlineCache = (data['offlineCache'] as bool?) ?? offlineCache;
      darkMode = (data['darkMode'] as bool?) ?? darkMode;
      pushNotifications =
          (data['pushNotifications'] as bool?) ?? pushNotifications;

      dailyReminderEnabled =
          (data['dailyReminderEnabled'] as bool?) ?? dailyReminderEnabled;

      final prefs = await SharedPreferences.getInstance();
      final userChoseLang = prefs.getBool('user_chose_language') ?? false;
      if (userChoseLang) {
        final lang = (data['languageCode'] as String?) ?? languageCode;
        final isValid =
        AppText.supportedLanguages.any((l) => l['code'] == lang);
        languageCode = isValid ? lang : 'en';
      }

      final src = (data['ratesSource'] as String?) ?? ratesSource;
      ratesSource = ['global', 'sanaa', 'aden'].contains(src) ? src : 'global';

      if (!_isSupportedCurrency(baseCurrency)) baseCurrency = 'USD';

      await _saveToPrefs();
    } catch (e) {
      debugPrint('❌ Error loading from Firestore: $e');
    }
  }

  Future<void> _save() async {
    try {
      await FirestoreService.instance.saveSettings(
        baseCurrency: baseCurrency,
        autoUpdate: autoUpdate,
        offlineCache: offlineCache,
        darkMode: darkMode,
        languageCode: languageCode,
        ratesSource: ratesSource,
        pushNotifications: pushNotifications,
        dailyReminderEnabled: dailyReminderEnabled,
      );
    } catch (e) {
      debugPrint('❌ Firestore save error (using local only): $e');
    }
    await _saveToPrefs();
  }

  // ─── Setters ──────────────────────────────────────────────────────────────
  void setBaseCurrency(String v) {
    final next = v.trim().toUpperCase();
    if (baseCurrency == next || !_isSupportedCurrency(next)) return;
    baseCurrency = next;
    notifyListeners();
    _save();
    _log('base_currency', next);
  }

  void setDarkMode(bool v) {
    if (darkMode == v) return;
    darkMode = v;
    notifyListeners();
    _save();
    _log('dark_mode', v);
  }

  Future<void> setLanguage(String code) async {
    if (languageCode == code) return;
    if (!AppText.supportedLanguages.any((l) => l['code'] == code)) return;
    languageCode = code;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_chose_language', true);

    notifyListeners();
    if (dailyReminderEnabled) {
      await _applyNotifications();
    }
    _save();
    _log('language', code);
  }

  Future<void> setRatesSource(String v) async {
    if (ratesSource == v) return;
    ratesSource = v;
    notifyListeners();
    await _save();
    _log('rates_source', v);
  }

  void setAutoUpdate(bool v) {
    if (autoUpdate == v) return;
    autoUpdate = v;
    notifyListeners();
    _save();
    _applyAutoUpdate();
    _log('auto_update', v);
  }

  void setOfflineCache(bool v) {
    if (offlineCache == v) return;
    offlineCache = v;
    notifyListeners();
    _save();
    _log('offline_cache', v);
  }

  Future<void> setPushNotifications(bool v) async {
    if (pushNotifications == v) return;
    pushNotifications = v;
    notifyListeners();
    await _applyNotifications();
    await _save();
    _log('push_notifications', v);
  }

  Future<void> setDailyReminder(bool v) async {
    if (dailyReminderEnabled == v) return;
    dailyReminderEnabled = v;
    notifyListeners();
    await _applyNotifications();
    await _save();
    _log('daily_reminder', v);
  }

  Future<void> clearCache() async {
    try {
      await FirestoreService.instance.clearSettings();
      await LocalPrefs.clearSettings();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_chose_language');

      _autoUpdateTimer?.cancel();
      _autoUpdateTimer = null;

      baseCurrency = 'USD';
      autoUpdate = true;
      offlineCache = true;
      darkMode = false;
      languageCode = _getDeviceLanguage();
      ratesSource = 'global';
      pushNotifications = true;
      dailyReminderEnabled = false;

      _applyAutoUpdate();
      await _applyNotifications();

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error clearing cache: $e');
    }
  }

  void _log(String setting, dynamic value) {
    FirebaseService.instance.logEvent(
      name: 'setting_changed',
      parameters: {'setting': setting, 'value': value.toString()},
    );
  }

  TextDirection getTextDirection() =>
      languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;

  AlignmentGeometry getAlignment() =>
      languageCode == 'ar' ? Alignment.centerRight : Alignment.centerLeft;

  String getSourceName(BuildContext context) {
    final isAr = languageCode == 'ar';
    if (ratesSource == 'sanaa') return isAr ? 'صنعاء' : 'Sanaa';
    if (ratesSource == 'aden') return isAr ? 'عدن' : 'Aden';
    return isAr ? 'عالمي' : 'Global';
  }
}
