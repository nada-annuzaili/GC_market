import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:html/parser.dart' as html_parser;

import '../firebase/firebase_service.dart';
import '../local/local_prefs.dart';

class ApiProxy {
  ApiProxy._();
  static final ApiProxy instance = ApiProxy._();

  Dio? _dio;

  static const String _exchangeRateUrl = 'https://open.er-api.com/v6/latest/YER';
  static const String _twelveDataUrl = 'https://api.twelvedata.com';
  static const String _goldApiUrl = 'https://www.gold-api.com';
  static const String _fmpStableUrl = 'https://financialmodelingprep.com/stable/quote';
  static const String _fmpLegacyUrl = 'https://financialmodelingprep.com/api/v3/quote';
  static const String _alphaVantageUrl = 'https://www.alphavantage.co/query';
  static const String _metalsDevUrl = 'https://api.metals.dev/v1/latest';
  static const String _yemenRatesUrl = 'https://www.2dec.net/rate.html';

  static const double _ozToGram = 31.1034768;

  _GoldRemoteConfig? _goldCfgCache;
  DateTime? _goldCfgCacheAt;
  static const Duration _goldCfgCacheTtl = Duration(minutes: 5);

  Dio get dio {
    if (_dio != null) return _dio!;
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    if (kDebugMode) {
      _dio!.interceptors.add(LogInterceptor(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ));
    }
    return _dio!;
  }

  void initialize() {}

  // -------------------- Rates --------------------
  Future<Map<String, double>> fetchGlobalRates() async {
    final res = await dio.get(_exchangeRateUrl);
    if (res.statusCode != 200) {
      throw Exception('Exchange rate API error: ${res.statusCode}');
    }

    final data = res.data as Map<String, dynamic>;
    if (data['result'] != 'success' || data['rates'] == null) {
      throw Exception('Invalid response: ${data['error-type'] ?? data}');
    }

    final ratesRaw = Map<String, dynamic>.from(data['rates'] as Map);
    final out = <String, double>{'YER': 1.0};

    for (final entry in ratesRaw.entries) {
      final code = entry.key.toUpperCase().trim();
      final v = (entry.value is num) ? (entry.value as num).toDouble() : null;
      if (v == null || v <= 0) continue;
      out[code] = 1.0 / v;
    }

    return out;
  }

  Future<Map<String, double>> fetchYemenRates({required String market}) async {
    final res = await dio.get(
      _yemenRatesUrl,
      options: Options(
        responseType: ResponseType.plain,
        headers: {'Accept': 'text/html'},
      ),
    );

    final body = res.data as String?;
    if (body == null || body.isEmpty) {
      throw Exception('Yemen rates page is empty');
    }

    final doc = html_parser.parse(body);
    final sectionTitle = market.toLowerCase() == 'aden' ? 'عدن' : 'صنعاء';

    final h2s = doc.querySelectorAll('h2');
    final targetH2 = h2s.firstWhere(
      (e) => e.text.trim() == sectionTitle,
      orElse: () => throw Exception('Section not found: $sectionTitle'),
    );

    var node = targetH2.nextElementSibling;
    while (node != null && node.localName != 'table') {
      node = node.nextElementSibling;
    }
    if (node == null) throw Exception('No table for $sectionTitle');

    final rows = node.querySelectorAll('tr');
    final out = <String, double>{'YER': 1.0};

    for (final row in rows) {
      final cols = row.querySelectorAll('td');
      if (cols.length < 4) continue;

      final nameAr = cols[0].text.trim();
      final sell = _toDouble(cols[1].text);
      final buy = _toDouble(cols[3].text);

      if ((sell == null || sell <= 0) && (buy == null || buy <= 0)) continue;

      final mid =
          (sell != null && buy != null) ? (sell + buy) / 2.0 : (sell ?? buy!);
      final code = _arabicToCode(nameAr);
      if (code == null) continue;

      out[code] = mid;
    }

    if (out.length <= 1) {
      throw Exception('No rates parsed from $sectionTitle');
    }

    return out;
  }

  // -------------------- Gold (Remote Config + Daily failover) --------------------
  _GoldRemoteConfig _defaultGoldConfig() {
    return const _GoldRemoteConfig(
      ttlMinutes: 60,
      overrideProviderId: '',
      providers: [
        _GoldProviderConfig(id: 'twelvedata', enabled: true, priority: 1),
        _GoldProviderConfig(id: 'goldapi', enabled: true, priority: 2),
        _GoldProviderConfig(id: 'fmp', enabled: true, priority: 3),
        _GoldProviderConfig(id: 'alphavantage', enabled: true, priority: 4),
        _GoldProviderConfig(id: 'metalsdev', enabled: true, priority: 5),
      ],
    );
  }

  _GoldRemoteConfig _parseGoldConfigFromRemote() {
    final defaults = _defaultGoldConfig();
    final rc = FirebaseService.instance.remoteConfig;

    final ttlRaw = rc.getInt('gold_ttl_minutes');
    final ttl = ttlRaw <= 0 ? defaults.ttlMinutes : ttlRaw;

    final override = rc.getString('gold_provider_override').trim().toLowerCase();

    final jsonStr = rc.getString('gold_providers_json').trim();
    if (jsonStr.isEmpty) {
      return _GoldRemoteConfig(
        ttlMinutes: ttl,
        overrideProviderId: override,
        providers: defaults.providers,
      );
    }

    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is! List) throw Exception('gold_providers_json must be a JSON array');

      final providers = <_GoldProviderConfig>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final m = Map<String, dynamic>.from(item);
        final id = (m['id'] as String?)?.trim().toLowerCase() ?? '';
        if (id.isEmpty) continue;

        final enabled = (m['enabled'] as bool?) ?? true;
        final priority = (m['priority'] is num)
            ? (m['priority'] as num).toInt()
            : int.tryParse('${m['priority']}') ?? 999;
        providers.add(_GoldProviderConfig(id: id, enabled: enabled, priority: priority));
      }

      if (providers.isEmpty) {
        return _GoldRemoteConfig(
          ttlMinutes: ttl,
          overrideProviderId: override,
          providers: defaults.providers,
        );
      }

      return _GoldRemoteConfig(
        ttlMinutes: ttl,
        overrideProviderId: override,
        providers: providers,
      );
    } catch (e) {
      debugPrint('⚠️ Invalid gold_providers_json in Remote Config: $e');
      return _GoldRemoteConfig(
        ttlMinutes: ttl,
        overrideProviderId: override,
        providers: defaults.providers,
      );
    }
  }

  Future<_GoldRemoteConfig> _getGoldRemoteConfig() async {
    final now = DateTime.now();
    if (_goldCfgCache != null && _goldCfgCacheAt != null) {
      if (now.difference(_goldCfgCacheAt!) <= _goldCfgCacheTtl) {
        return _goldCfgCache!;
      }
    }

    final cfg = _parseGoldConfigFromRemote();
    _goldCfgCache = cfg;
    _goldCfgCacheAt = now;
    return cfg;
  }

  String _utcDayKey(DateTime d) {
    final u = d.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year}-${two(u.month)}-${two(u.day)}';
  }

  Future<String> _selectActiveProviderForToday({
    required List<_GoldProviderConfig> enabledProviders,
    required String overrideProviderId,
    required DateTime now,
  }) async {
    final topId = enabledProviders.first.id;
    final today = _utcDayKey(now);
    final (savedProvider, savedDay) = await LocalPrefs.loadGoldActiveProvider();

    if (overrideProviderId.isNotEmpty) {
      final hasOverride = enabledProviders.any((p) => p.id == overrideProviderId);
      if (hasOverride) {
        await LocalPrefs.saveGoldActiveProvider(providerId: overrideProviderId, utcDayKey: today);
        return overrideProviderId;
      }
    }

    if (savedProvider == null || savedDay == null || savedDay != today) {
      await LocalPrefs.saveGoldActiveProvider(providerId: topId, utcDayKey: today);
      return topId;
    }

    final stillEnabled = enabledProviders.any((p) => p.id == savedProvider);
    if (!stillEnabled) {
      await LocalPrefs.saveGoldActiveProvider(providerId: topId, utcDayKey: today);
      return topId;
    }

    return savedProvider;
  }

  Future<double> fetchGoldPriceUsdPerOunce({Duration? ttl}) async {
    final cfg = await _getGoldRemoteConfig();
    final effectiveTtl = ttl ?? Duration(minutes: cfg.ttlMinutes);

    final (cachedPrice, cachedAt) = await LocalPrefs.loadLastGoldUsdOz();
    final now = DateTime.now();
    if (cachedPrice != null && cachedAt != null) {
      final age = now.difference(cachedAt);
      if (age <= effectiveTtl) {
        debugPrint('✅ Gold cache hit (${age.inMinutes}m old)');
        return cachedPrice;
      }
    }

    final providers = cfg.providers.where((p) => p.enabled).toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
    if (providers.isEmpty) {
      if (cachedPrice != null) return cachedPrice;
      throw Exception('No enabled gold providers in Remote Config');
    }

    final activeProviderId = await _selectActiveProviderForToday(
      enabledProviders: providers,
      overrideProviderId: cfg.overrideProviderId,
      now: now,
    );

    int startIdx = providers.indexWhere((p) => p.id == activeProviderId);
    if (startIdx < 0) startIdx = 0;

    final dayKey = _utcDayKey(now);
    Object? lastErr;

    for (int i = startIdx; i < providers.length; i++) {
      final id = providers[i].id;
      try {
        final price = await _fetchGoldFromProvider(id);
        if (price > 0) {
          await LocalPrefs.saveLastGoldUsdOz(priceUsdPerOz: price, at: now);
          await LocalPrefs.saveGoldActiveProvider(providerId: id, utcDayKey: dayKey);
          debugPrint('✅ Gold fetched from $id: $price');
          return price;
        }
        throw Exception('Invalid non-positive price from $id');
      } catch (e) {
        lastErr = e;
        debugPrint('❌ Gold provider failed ($id): $e');
        if (i + 1 < providers.length) {
          await LocalPrefs.saveGoldActiveProvider(
            providerId: providers[i + 1].id,
            utcDayKey: dayKey,
          );
        }
      }
    }

    if (cachedPrice != null) {
      debugPrint('⚠️ All providers failed, serving stale cached gold price');
      return cachedPrice;
    }

    throw Exception('All gold providers failed. Last error: $lastErr');
  }

  Future<double> _fetchGoldFromProvider(String id) async {
    switch (id.toLowerCase().trim()) {
      case 'twelvedata':
        return _fetchGoldFromTwelveData();
      case 'goldapi':
        return _fetchGoldFromGoldApi();
      case 'fmp':
        return _fetchGoldFromFmp();
      case 'alphavantage':
        return _fetchGoldFromAlphaVantage();
      case 'metalsdev':
        return _fetchGoldFromMetalsDev();
      default:
        throw Exception('Unknown gold provider id: $id');
    }
  }

  Future<double> _fetchGoldFromTwelveData() async {
    final apiKey = dotenv.env['TWELVE_DATA_KEY'] ?? '';
    if (apiKey.isEmpty) throw Exception('TWELVE_DATA_KEY missing in .env');

    final res = await dio.get(
      '$_twelveDataUrl/price',
      queryParameters: {'symbol': 'XAU/USD', 'apikey': apiKey},
    );
    if (res.statusCode != 200) throw Exception('TwelveData error: ${res.statusCode}');

    final data = res.data as Map<String, dynamic>;
    final price = double.tryParse('${data['price'] ?? ''}');
    if (price == null || price <= 0) throw Exception('Invalid TwelveData response: $data');
    return price;
  }

  Future<double> _fetchGoldFromGoldApi() async {
    final res = await dio.get('$_goldApiUrl/price/XAU');
    if (res.statusCode != 200) throw Exception('Gold-API error: ${res.statusCode}');

    final data = res.data as Map<String, dynamic>;
    final p = (data['price'] is num) ? (data['price'] as num).toDouble() : null;
    if (p != null && p > 0) return p;

    final g24 = (data['price_gram_24k'] is num) ? (data['price_gram_24k'] as num).toDouble() : null;
    if (g24 != null && g24 > 0) return g24 * _ozToGram;

    throw Exception('Invalid Gold-API response: $data');
  }

  Future<double> _fetchGoldFromFmp() async {
    final apiKey = dotenv.env['FMP_KEY'] ?? '';
    if (apiKey.isEmpty) throw Exception('FMP_KEY missing in .env');

    Response<dynamic> res = await dio.get(
      _fmpStableUrl,
      queryParameters: {'symbol': 'XAUUSD', 'apikey': apiKey},
    );
    if (res.statusCode != 200 || res.data == null) {
      res = await dio.get(
        '$_fmpLegacyUrl/XAUUSD',
        queryParameters: {'apikey': apiKey},
      );
    }

    final data = res.data;
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map) {
        final price = (first['price'] is num) ? (first['price'] as num).toDouble() : null;
        if (price != null && price > 0) return price;
      }
    }
    throw Exception('Invalid FMP response: $data');
  }

  Future<double> _fetchGoldFromAlphaVantage() async {
    final apiKey = dotenv.env['ALPHA_VANTAGE_KEY'] ?? '';
    if (apiKey.isEmpty) throw Exception('ALPHA_VANTAGE_KEY missing in .env');

    final res = await dio.get(
      _alphaVantageUrl,
      queryParameters: {
        'function': 'GLOBAL_QUOTE',
        'symbol': 'XAUUSD',
        'apikey': apiKey,
      },
    );
    if (res.statusCode != 200) throw Exception('Alpha Vantage error: ${res.statusCode}');

    final data = res.data as Map<String, dynamic>;
    final quote = (data['Global Quote'] is Map)
        ? Map<String, dynamic>.from(data['Global Quote'] as Map)
        : <String, dynamic>{};
    final price = double.tryParse('${quote['05. price'] ?? ''}');
    if (price == null || price <= 0) throw Exception('Invalid Alpha Vantage response: $data');
    return price;
  }

  Future<double> _fetchGoldFromMetalsDev() async {
    final apiKey = dotenv.env['METALS_DEV_KEY'] ?? '';
    if (apiKey.isEmpty) throw Exception('METALS_DEV_KEY missing in .env');

    // Endpoint shape can vary by plan/version; parse defensively.
    final res = await dio.get(
      _metalsDevUrl,
      queryParameters: {'api_key': apiKey, 'currency': 'USD', 'unit': 'toz', 'symbols': 'XAU'},
    );
    if (res.statusCode != 200) throw Exception('metals.dev error: ${res.statusCode}');

    final data = res.data as Map<String, dynamic>;

    final rates = (data['rates'] is Map) ? Map<String, dynamic>.from(data['rates'] as Map) : <String, dynamic>{};
    final xau = (rates['XAU'] is num) ? (rates['XAU'] as num).toDouble() : null;
    if (xau != null && xau > 0) {
      // Usually this is XAU per USD; convert to USD per XAU.
      return 1.0 / xau;
    }

    final metals = (data['metals'] is Map) ? Map<String, dynamic>.from(data['metals'] as Map) : <String, dynamic>{};
    final gold = (metals['gold'] is num) ? (metals['gold'] as num).toDouble() : null;
    if (gold != null && gold > 0) return gold;

    throw Exception('Invalid metals.dev response: $data');
  }

  Future<GoldPrices> fetchGoldPrices({
    required String baseCurrency,
    required Map<String, double> toYerRates,
    Duration? ttl,
  }) async {
    final usdPerOunce = await fetchGoldPriceUsdPerOunce(ttl: ttl);
    final usdPerGram = usdPerOunce / _ozToGram;

    final base = baseCurrency.toUpperCase().trim();
    double usdToBase = 1.0;

    if (base != 'USD') {
      final usdToYer = toYerRates['USD'] ?? 0.0;
      final baseToYer = toYerRates[base] ?? 0.0;

      if (usdToYer > 0 && baseToYer > 0) {
        usdToBase = usdToYer / baseToYer;
      } else {
        debugPrint('⚠️ No rate for $base, using USD');
      }
    }

    final perGram24k = usdPerGram * usdToBase;

    return GoldPrices(
      p24: perGram24k,
      p22: perGram24k * (22 / 24),
      p21: perGram24k * (21 / 24),
      p18: perGram24k * (18 / 24),
    );
  }

  double? _toDouble(String s) {
    final clean = s.replaceAll(',', '').trim();
    return double.tryParse(clean);
  }

  String? _arabicToCode(String ar) {
    final t = ar.trim();
    if (t.contains('دولار') && (t.contains('أمريكي') || t.contains('امريكي'))) return 'USD';
    if (t.contains('ريال') && t.contains('سعودي')) return 'SAR';
    if (t.contains('يورو')) return 'EUR';
    if (t.contains('درهم') && (t.contains('إماراتي') || t.contains('اماراتي'))) return 'AED';
    if (t.contains('جنيه') && t.contains('مصري')) return 'EGP';
    if (t.contains('دينار') && (t.contains('أردني') || t.contains('اردني'))) return 'JOD';
    if (t.contains('دينار') && t.contains('كويتي')) return 'KWD';
    if (t.contains('ريال') && t.contains('قطري')) return 'QAR';
    if (t.contains('دينار') && t.contains('بحريني')) return 'BHD';
    if (t.contains('ريال') && (t.contains('عُماني') || t.contains('عماني'))) return 'OMR';
    if (t.contains('جنيه') && (t.contains('إسترليني') || t.contains('استرليني'))) return 'GBP';
    return null;
  }
}

class GoldPrices {
  final double p24;
  final double p22;
  final double p21;
  final double p18;

  const GoldPrices({
    required this.p24,
    required this.p22,
    required this.p21,
    required this.p18,
  });
}

class _GoldProviderConfig {
  final String id;
  final bool enabled;
  final int priority;
  const _GoldProviderConfig({
    required this.id,
    required this.enabled,
    required this.priority,
  });
}

class _GoldRemoteConfig {
  final int ttlMinutes;
  final String overrideProviderId;
  final List<_GoldProviderConfig> providers;
  const _GoldRemoteConfig({
    required this.ttlMinutes,
    required this.overrideProviderId,
    required this.providers,
  });
}
