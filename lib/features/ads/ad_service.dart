import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static InterstitialAd? _interstitialAd;
  static int _numInterstitialLoadAttempts = 0;
  static const int maxFailedLoadAttempts = 3;

  static Future<void> init() async {
    await MobileAds.instance.initialize();
    // إضافة معرف جهازك كجهاز اختبار لضمان وصول الإعلانات
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(testDeviceIds: ['A20AF6FE6DD8FDE5BC2F14DA6EEAA2E7']),
    );
    debugPrint('Ads Initialized with test device ID');
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256069004541/1033173712'; // Test ID
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256069004541/4411468910'; // Test ID
    }
    throw UnsupportedError('Unsupported platform');
  }

  static void createInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          debugPrint('InterstitialAd loaded successfully');
          _interstitialAd = ad;
          _numInterstitialLoadAttempts = 0;
          _interstitialAd!.setImmersiveMode(true);
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('InterstitialAd failed to load: $error');
          _numInterstitialLoadAttempts += 1;
          _interstitialAd = null;
          // تقليل المحاولات التلقائية لتجنب حظر الطلبات
          if (_numInterstitialLoadAttempts < 2) {
            Future.delayed(const Duration(seconds: 10), () => createInterstitialAd());
          }
        },
      ),
    );
  }

  static void showInterstitialAd() {
    if (_interstitialAd == null) {
      createInterstitialAd();
      return;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (InterstitialAd ad) =>
          print('ad onAdShowedFullScreenContent.'),
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        ad.dispose();
        createInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        ad.dispose();
        createInterstitialAd();
      },
    );
    _interstitialAd!.show();
    _interstitialAd = null;
  }
}
