// path: lib/core/firestore/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _settingsDoc =>
      _db.collection('app').doc('settings');

  DocumentReference<Map<String, dynamic>> get _favoritesDoc =>
      _db.collection('app').doc('favorites');

  DocumentReference<Map<String, dynamic>> _ratesDoc(String market) =>
      _db.collection('rates').doc(market);

  // ---------- Settings ----------
  Future<void> saveSettings({
    required String baseCurrency,
    required bool autoUpdate,
    required bool offlineCache,
    required bool darkMode,
    required String languageCode,
    required String ratesSource,
    required bool pushNotifications,
    required bool dailyReminderEnabled,
  }) async {
    await _settingsDoc.set({
      'baseCurrency': baseCurrency,
      'autoUpdate': autoUpdate,
      'offlineCache': offlineCache,
      'darkMode': darkMode,
      'languageCode': languageCode,
      'ratesSource': ratesSource,
      'pushNotifications': pushNotifications,
      'dailyReminderEnabled': dailyReminderEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> loadSettings() async {
    final snap = await _settingsDoc.get();
    if (!snap.exists) return null;
    return snap.data();
  }

  Future<void> clearSettings() async {
    await _settingsDoc.delete();
  }

  // ---------- ✅ Gold Remote Config (Providers/TTL/Override) ----------
  /// Reads:
  /// - goldTtlMinutes (int)
  /// - goldProviderOverride (string)
  /// - goldProviders (array of maps: {id, enabled, priority})
  Future<GoldRemoteConfig> loadGoldRemoteConfig() async {
    final snap = await _settingsDoc.get();
    if (!snap.exists || snap.data() == null) {
      return const GoldRemoteConfig.defaults();
    }

    final data = snap.data()!;

    final ttl = (data['goldTtlMinutes'] is num)
        ? (data['goldTtlMinutes'] as num).toInt()
        : int.tryParse('${data['goldTtlMinutes']}');

    final override = (data['goldProviderOverride'] as String?)?.trim() ?? '';

    final rawProviders = data['goldProviders'];
    final providers = <GoldProviderConfig>[];

    if (rawProviders is List) {
      for (final item in rawProviders) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);

        final id = (map['id'] as String?)?.trim() ?? '';
        if (id.isEmpty) continue;

        final enabled = (map['enabled'] as bool?) ?? true;

        final pr = (map['priority'] is num)
            ? (map['priority'] as num).toInt()
            : int.tryParse('${map['priority']}') ?? 999;

        providers.add(GoldProviderConfig(
          id: id.toLowerCase().trim(),
          enabled: enabled,
          priority: pr,
        ));
      }
    }

    return GoldRemoteConfig(
      ttlMinutes: (ttl == null || ttl <= 0) ? 60 : ttl,
      overrideProviderId: override.toLowerCase(),
      providers: providers.isEmpty ? const GoldRemoteConfig.defaults().providers : providers,
    );
  }

  // ---------- Favorites ----------
  Future<void> saveFavorites(Set<String> favs) async {
    await _favoritesDoc.set({
      'items': favs.toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Set<String>> loadFavorites() async {
    final snap = await _favoritesDoc.get();
    if (!snap.exists) return <String>{};

    final data = snap.data();
    final list = (data?['items'] as List?)?.cast<String>() ?? <String>[];
    return list.toSet();
  }

  Future<void> clearFavorites() async {
    await _favoritesDoc.delete();
  }

  // ---------- Yemen Rates (Sanaa/Aden) ----------
  Future<Map<String, dynamic>> loadYemenMarket(String market) async {
    final snap = await _ratesDoc(market).get();
    if (!snap.exists) {
      throw Exception("Missing Firestore doc: rates/$market");
    }

    final data = snap.data();
    if (data == null) throw Exception("Empty Firestore doc: rates/$market");

    final ratesAny = data["rates"];
    if (ratesAny == null || ratesAny is! Map) {
      throw Exception("Invalid rates map in rates/$market");
    }

    return {
      "rates": Map<String, dynamic>.from(ratesAny),
      "updatedAt": data["updatedAt"],
    };
  }
}

// ---------- Models ----------
class GoldProviderConfig {
  final String id;        // e.g. "twelvedata"
  final bool enabled;     // enabled/disabled remotely
  final int priority;     // smaller = first
  const GoldProviderConfig({
    required this.id,
    required this.enabled,
    required this.priority,
  });
}

class GoldRemoteConfig {
  final int ttlMinutes;
  final String overrideProviderId;
  final List<GoldProviderConfig> providers;

  const GoldRemoteConfig({
    required this.ttlMinutes,
    required this.overrideProviderId,
    required this.providers,
  });

  const GoldRemoteConfig.defaults()
      : ttlMinutes = 60,
        overrideProviderId = '',
        providers = const [
          GoldProviderConfig(id: 'twelvedata', enabled: true, priority: 1),
          GoldProviderConfig(id: 'metalpriceapi', enabled: false, priority: 2),
          GoldProviderConfig(id: 'goldapi', enabled: false, priority: 3),
          GoldProviderConfig(id: 'provider4', enabled: false, priority: 4),
          GoldProviderConfig(id: 'provider5', enabled: false, priority: 5),
        ];
}