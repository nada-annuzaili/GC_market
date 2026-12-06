import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_proxy.dart';
import '../../core/firestore/firestore_service.dart';
import '../../core/firebase/firebase_service.dart';
import '../../core/localization/app_text.dart';

enum RatesFilter { all, favorites }
enum RatesSort { code, value }
enum RatesSource { globalFx, yemenSanaa, yemenAden }

class RatesProvider extends ChangeNotifier {
  // 1 وحدة من العملة = كم ريال يمني
  final Map<String, double> toYer = {'YER': 1.0};

  DateTime lastUpdate = DateTime.now();
  bool isLoading = false;
  RatesFilter filter = RatesFilter.all;
  RatesSort sort = RatesSort.code;
  RatesSource source = RatesSource.globalFx;

  // العملات الممنوعة من الظهور
  static const Set<String> _blockedCodes = {'ILS'};

  String _baseCurrency = 'USD';
  final Set<String> _favorites = {};
  int _interstitialAdCounter = 0;

  String get baseCurrency => _baseCurrency;
  int get interstitialAdCounter => _interstitialAdCounter;

  // ─── المفضلة ──────────────────────────────────────────────────────────────

  Future<void> loadFavoritesFromFirestore() async {
    final favs = await FirestoreService.instance.loadFavorites();
    _favorites..clear()..addAll(favs);
    await _loadCache();
    notifyListeners();
  }

  bool isFav(String code) => _favorites.contains(code.trim().toUpperCase());

  Future<void> toggleFav(String code) async {
    final c = code.trim().toUpperCase();
    if (_blockedCodes.contains(c)) return;

    final wasFav = _favorites.contains(c);
    wasFav ? _favorites.remove(c) : _favorites.add(c);

    await FirestoreService.instance.saveFavorites(_favorites);
    notifyListeners();

    FirebaseService.instance.logEvent(
      name: wasFav ? 'favorite_removed' : 'favorite_added',
      parameters: {'currency_code': c},
    );
  }

  // ─── الفلترة والترتيب ─────────────────────────────────────────────────────

  void setFilter(RatesFilter f) {
    filter = f;
    notifyListeners();
  }

  void setSort(RatesSort s) {
    sort = s;
    notifyListeners();
  }

  // ─── العملة الأساسية ──────────────────────────────────────────────────────

  Future<void> setBaseCurrency(String code) async {
    final next = code.toUpperCase().trim();
    if (_blockedCodes.contains(next)) return;

    _baseCurrency = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('base_currency', _baseCurrency);
    notifyListeners();
  }

  // ─── المصدر ───────────────────────────────────────────────────────────────

  Future<void> setSourceFromSettings(String v, {bool fetch = true}) async {
    if (v == 'sanaa') {
      if (fetch) {
        await setSource(RatesSource.yemenSanaa);
      } else {
        source = RatesSource.yemenSanaa;
        notifyListeners();
      }
    } else if (v == 'aden') {
      if (fetch) {
        await setSource(RatesSource.yemenAden);
      } else {
        source = RatesSource.yemenAden;
        notifyListeners();
      }
    } else {
      if (fetch) {
        await setSource(RatesSource.globalFx);
      } else {
        source = RatesSource.globalFx;
        notifyListeners();
      }
    }
  }

  Future<void> setSource(RatesSource s) async {
    source = s;
    notifyListeners();
    await fetchRates();
  }

  // ─── ✅ التوافق مع RatesScreen ────────────────────────────────────────────
  // في RatesScreen يتم استدعاء loadRates()
  // أضفناها هنا لتفادي الخطأ + تحميل كاش أولاً
  Future<void> loadRates() async {
    await _loadCache();   // عرض بيانات قديمة بسرعة (إن وجدت)
    await fetchRates();   // ثم تحديث من المصدر الحالي
  }

  // ─── جلب الأسعار ─────────────────────────────────────────────────────────

  Future<void> loadCacheOnly() async {
    await _loadCache();
    notifyListeners();
  }

  Future<void> fetchRates() async {
    isLoading = true;
    notifyListeners();

    try {
      Map<String, double> result;

      if (source == RatesSource.globalFx) {
        // ✅ من api_proxy
        result = await ApiProxy.instance.fetchGlobalRates();
        lastUpdate = DateTime.now();
      } else {
        // ✅ أسعار اليمن من Firestore
        final market = source == RatesSource.yemenSanaa ? 'sanaa' : 'aden';
        final data = await FirestoreService.instance.loadYemenMarket(market);

        if (data['rates'] == null) {
          throw Exception('No Yemen data in Firestore for $market');
        }

        final raw = Map<String, dynamic>.from(data['rates'] as Map);
        result = {'YER': 1.0};

        for (final e in raw.entries) {
          final code = e.key.toUpperCase().trim();
          if (_blockedCodes.contains(code)) continue;

          final v = (e.value is num)
              ? (e.value as num).toDouble()
              : double.tryParse('${e.value}');
          if (v == null || v <= 0) continue;

          result[code] = v;
        }

        final updatedAt = data['updatedAt'];
        if (updatedAt != null) {
          try {
            lastUpdate = (updatedAt as dynamic).toDate();
          } catch (_) {
            lastUpdate = DateTime.now();
          }
        } else {
          lastUpdate = DateTime.now();
        }
      }

      // إزالة العملات الممنوعة
      result.removeWhere((k, _) => _blockedCodes.contains(k.toUpperCase().trim()));

      toYer..clear()..addAll(result);
      await _saveCache();

      FirebaseService.instance.logEvent(
        name: 'rates_refresh_success',
        parameters: {'source': source.name, 'currencies_count': toYer.length},
      );

      debugPrint('✅ Rates fetched (${source.name}): ${toYer.length} currencies');
    } catch (e) {
      debugPrint('❌ fetchRates error: $e');

      FirebaseService.instance.logEvent(
        name: 'rates_refresh_error',
        parameters: {'source': source.name, 'error': e.toString()},
      );

      await _loadCache();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshRates() async => fetchRates();

  // ─── بناء قائمة العرض ────────────────────────────────────────────────────

  List<Map<String, dynamic>> getView({
    required String baseCurrency,
    String query = '',
    String lang = 'en',
  }) {
    final base = baseCurrency.trim().toUpperCase();
    final safeBase = _blockedCodes.contains(base) ? 'USD' : base;
    final baseToYer = toYer[safeBase] ?? 1.0;
    final q = query.trim().toUpperCase();
    final items = <Map<String, dynamic>>[];

    for (final entry in toYer.entries) {
      final code = entry.key.toUpperCase();
      if (_blockedCodes.contains(code)) continue;

      final name = AppText.currencyName(lang, code);
      if (q.isNotEmpty && !code.contains(q) && !name.toUpperCase().contains(q)) {
        continue;
      }

      final valueInBase = baseToYer == 0 ? 0.0 : entry.value / baseToYer;
      items.add({'code': code, 'name': name, 'value': valueInBase, 'unit': safeBase});
    }

    Iterable<Map<String, dynamic>> filtered = items;
    if (filter == RatesFilter.favorites) {
      filtered = filtered.where((r) => isFav(r['code'] as String));
    }

    final list = filtered.toList();
    if (sort == RatesSort.code) {
      list.sort((a, b) => (a['code'] as String).compareTo(b['code'] as String));
    } else {
      list.sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));
    }

    return list;
  }

  // ─── الكاش المحلي ────────────────────────────────────────────────────────

  static const _cacheKey = 'rates_cache_toYer';
  static const _cacheTimeKey = 'rates_cache_time';
  static const _cacheSourceKey = 'rates_cache_source';

  Future<void> _saveCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(toYer));
    await prefs.setInt(_cacheTimeKey, lastUpdate.millisecondsSinceEpoch);
    await prefs.setString(_cacheSourceKey, source.name);
  }

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();

    final str = prefs.getString(_cacheKey);
    if (str != null && str.isNotEmpty) {
      try {
        final decoded = jsonDecode(str) as Map<String, dynamic>;
        toYer
          ..clear()
          ..addAll(decoded.map((k, v) {
            final numVal = v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0.0;
            return MapEntry(k.toUpperCase(), numVal);
          }));

        toYer.removeWhere((k, _) => _blockedCodes.contains(k.toUpperCase().trim()));

        final t = prefs.getInt(_cacheTimeKey);
        if (t != null) lastUpdate = DateTime.fromMillisecondsSinceEpoch(t);

        final s = prefs.getString(_cacheSourceKey);
        if (s != null) {
          source = RatesSource.values.firstWhere(
                (e) => e.name == s,
            orElse: () => RatesSource.globalFx,
          );
        }
      } catch (_) {}
    }

    _baseCurrency = prefs.getString('base_currency') ?? 'USD';
    if (_blockedCodes.contains(_baseCurrency.toUpperCase().trim())) {
      _baseCurrency = 'USD';
      await prefs.setString('base_currency', _baseCurrency);
    }

    await _loadAdCounter();
  }

  // ─── عداد الإعلانات ───────────────────────────────────────────────────────

  void updateInterstitialAdCounter(int value) {
    _interstitialAdCounter = value;
    _saveAdCounter();
    notifyListeners();
  }

  Future<void> _saveAdCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('interstitial_ad_counter', _interstitialAdCounter);
  }

  Future<void> _loadAdCounter() async {
    final prefs = await SharedPreferences.getInstance();
    _interstitialAdCounter = prefs.getInt('interstitial_ad_counter') ?? 0;
  }
}
