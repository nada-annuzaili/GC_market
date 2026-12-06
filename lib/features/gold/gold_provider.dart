// path: lib/features/gold/gold_provider.dart
import 'package:flutter/foundation.dart';

import '../../core/api/api_proxy.dart';
import '../../core/firebase/firebase_service.dart';
import '../rates/rates_provider.dart';

class GoldProvider extends ChangeNotifier {
  bool isLoading = false;
  DateTime lastUpdate = DateTime.now();

  double p24 = 0;
  double p22 = 0;
  double p21 = 0;
  double p18 = 0;

  Future<void> refresh({
    required String baseCurrency,
    required RatesProvider ratesProvider,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      // ✅ ApiProxy handles: cache TTL + multi-provider fallback + Firestore config
      final prices = await ApiProxy.instance.fetchGoldPrices(
        baseCurrency: baseCurrency,
        toYerRates: ratesProvider.toYer,
      );

      p24 = prices.p24;
      p22 = prices.p22;
      p21 = prices.p21;
      p18 = prices.p18;
      lastUpdate = DateTime.now();

      FirebaseService.instance.logEvent(
        name: 'gold_refresh_success',
        parameters: {'price_24k': p24, 'base_currency': baseCurrency},
      );

      debugPrint('✅ Gold refreshed: $baseCurrency — 24k = $p24');
    } catch (e) {
      debugPrint('❌ Gold refresh error: $e');

      FirebaseService.instance.logEvent(
        name: 'gold_refresh_error',
        parameters: {'error': e.toString()},
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}