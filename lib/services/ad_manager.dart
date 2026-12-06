
import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class InterstitialAdManager {
  // Singleton pattern
  static final InterstitialAdManager _instance = InterstitialAdManager._internal();
  factory InterstitialAdManager() {
    return _instance;
  }
  InterstitialAdManager._internal();

  InterstitialAd? _interstitialAd;
  int _navigationCount = 0;
  final int _adFrequency = 3;

  // Use test ad units for development
  static final String _adUnitId = Platform.isAndroid
      ? 'ca-app-pub-3940256098948321/1033173712'
      : 'ca-app-pub-3940256098948321/4411468910';

  void init() {
    _loadAd();
  }

  void _loadAd() {
    InterstitialAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _setFullScreenContentCallbacks();
        },
        onAdFailedToLoad: (error) {
          print('InterstitialAd failed to load: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  void _setFullScreenContentCallbacks() {
    if (_interstitialAd == null) return;
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => print('$ad onAdShowedFullScreenContent'),
      onAdDismissedFullScreenContent: (ad) {
        print('$ad onAdDismissedFullScreenContent');
        ad.dispose();
        _loadAd(); // Preload the next ad
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('$ad onAdFailedToShowFullScreenContent: $error');
        ad.dispose();
        _loadAd(); // Preload the next ad
      },
    );
  }

  void showAdIfNeeded() {
    _navigationCount++;
    if (_navigationCount >= _adFrequency) {
      if (_interstitialAd != null) {
        _interstitialAd!.show();
        _navigationCount = 0; // Reset counter
      } else {
        print("Interstitial ad is not ready yet.");
        _navigationCount = 0; // Reset counter anyway to avoid showing ad on next navigation
      }
    }
  }

  void dispose() {
    _interstitialAd?.dispose();
  }
}
