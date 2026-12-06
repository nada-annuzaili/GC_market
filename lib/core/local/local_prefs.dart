// path: lib/core/local/local_prefs.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalPrefs {
  LocalPrefs._();

  static const _kBaseCurrency = 'base_currency';
  static const _kAutoUpdate = 'auto_update';
  static const _kOfflineCache = 'offline_cache';
  static const _kDarkMode = 'dark_mode';
  static const _kLanguageCode = 'language_code';
  static const _kRatesSource = 'rates_source';
  static const _kPushNotifications = 'push_notifications';
  static const _kDailyReminder = 'daily_reminder_enabled';

  static const _kLastGoldPrice = 'last_gold_price_usd_oz';
  static const _kLastGoldTime = 'last_gold_time_ms';
  static const _kGoldActiveProviderId = 'gold_active_provider_id';
  static const _kGoldActiveProviderDayUtc = 'gold_active_provider_day_utc';

  static const _kLastRatesJson = 'last_rates_json';

  static Future<void> saveSettings({
    required String baseCurrency,
    required bool autoUpdate,
    required bool offlineCache,
    required bool darkMode,
    required String languageCode,
    required String ratesSource,
    required bool pushNotifications,
    required bool dailyReminderEnabled,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kBaseCurrency, baseCurrency);
    await sp.setBool(_kAutoUpdate, autoUpdate);
    await sp.setBool(_kOfflineCache, offlineCache);
    await sp.setBool(_kDarkMode, darkMode);
    await sp.setString(_kLanguageCode, languageCode);
    await sp.setString(_kRatesSource, ratesSource);
    await sp.setBool(_kPushNotifications, pushNotifications);
    await sp.setBool(_kDailyReminder, dailyReminderEnabled);
  }

  static Future<Map<String, dynamic>?> loadSettings() async {
    final sp = await SharedPreferences.getInstance();
    if (!sp.containsKey(_kBaseCurrency) && !sp.containsKey(_kAutoUpdate)) {
      return null;
    }

    return {
      'baseCurrency': sp.getString(_kBaseCurrency) ?? 'USD',
      'autoUpdate': sp.getBool(_kAutoUpdate) ?? true,
      'offlineCache': sp.getBool(_kOfflineCache) ?? true,
      'darkMode': sp.getBool(_kDarkMode) ?? false,
      'languageCode': sp.getString(_kLanguageCode) ?? 'en',
      'ratesSource': sp.getString(_kRatesSource) ?? 'global',
      'pushNotifications': sp.getBool(_kPushNotifications) ?? true,
      'dailyReminderEnabled': sp.getBool(_kDailyReminder) ?? false,
    };
  }

  static Future<void> clearSettings() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }

  static Future<void> saveLastGoldUsdOz({
    required double priceUsdPerOz,
    required DateTime at,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setDouble(_kLastGoldPrice, priceUsdPerOz);
    await sp.setInt(_kLastGoldTime, at.millisecondsSinceEpoch);
  }

  static Future<(double? price, DateTime? at)> loadLastGoldUsdOz() async {
    final sp = await SharedPreferences.getInstance();
    final p = sp.getDouble(_kLastGoldPrice);
    final t = sp.getInt(_kLastGoldTime);
    return (p, t == null ? null : DateTime.fromMillisecondsSinceEpoch(t));
  }

  static Future<void> saveGoldActiveProvider({
    required String providerId,
    required String utcDayKey,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kGoldActiveProviderId, providerId.trim().toLowerCase());
    await sp.setString(_kGoldActiveProviderDayUtc, utcDayKey.trim());
  }

  static Future<(String? providerId, String? utcDayKey)>
  loadGoldActiveProvider() async {
    final sp = await SharedPreferences.getInstance();
    final provider = sp.getString(_kGoldActiveProviderId);
    final day = sp.getString(_kGoldActiveProviderDayUtc);
    return (provider, day);
  }

  static Future<void> saveLastRatesJson(Map<String, double> rates) async {
    final sp = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(rates);
    await sp.setString(_kLastRatesJson, jsonStr);
  }

  static Future<Map<String, double>?> loadLastRatesJson() async {
    final sp = await SharedPreferences.getInstance();
    final str = sp.getString(_kLastRatesJson);
    if (str == null || str.isEmpty) return null;
    try {
      final decoded = jsonDecode(str) as Map<String, dynamic>;
      return decoded.map((k, v) {
        final n =
            (v is num) ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0;
        return MapEntry(k.toUpperCase(), n);
      });
    } catch (_) {
      return null;
    }
  }

  static Future<void> setDailyReminderEnabled(bool enabled) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kDailyReminder, enabled);
  }

  static Future<bool> getDailyReminderEnabled() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kDailyReminder) ?? false;
  }
}
