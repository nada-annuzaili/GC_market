import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../ad_helper.dart';
import '../../features/ads/ad_service.dart';
import '../../features/calculator/calculator_screen.dart';
import '../../features/gold/gold_screen.dart';
import '../../features/rates/rates_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/settings_provider.dart';
import '../firebase/firebase_service.dart';
import '../localization/app_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  int _adCounter = 0;
  static const int _adFrequency = 3;

  final List<Widget> screens = const [
    RatesScreen(),
    GoldScreen(),
    CalculatorScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();

    _initGoogleMobileAds();

    FirebaseService.instance.logScreenView(
      screenName: 'HomeScreen',
      screenClass: 'HomeScreen',
    );
  }

  Future<void> _initGoogleMobileAds() async {
    await MobileAds.instance.initialize();
    _loadBannerAd();
    AdService.createInterstitialAd();
  }

  void _loadBannerAd() {
    BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _bannerAd = ad as BannerAd;
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          print('❌ Failed to load banner ad: ${err.message}');
          ad.dispose();
          setState(() => _isBannerAdLoaded = false);
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
      ),
    ).load();
  }

  void _onTabTapped(int index) {
    FirebaseService.instance.logEvent(
      name: 'tab_changed',
      parameters: {
        'from_tab': currentIndex,
        'to_tab': index,
      },
    );

    _adCounter++;
    if (_adCounter >= _adFrequency) {
      _adCounter = 0;
      AdService.showInterstitialAd();
    }

    setState(() {
      currentIndex = index;
    });
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              colorScheme.surface,
            ],
          ),
        ),
        child: screens[currentIndex],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isBannerAdLoaded && _bannerAd != null)
            SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.outline.withOpacity(
                    Theme.of(context).brightness == Brightness.dark ? 0.32 : 0.18,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: _onTabTapped,
                backgroundColor: Colors.transparent,
                elevation: 0,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: colorScheme.primary,
                unselectedItemColor: colorScheme.onSurfaceVariant,
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
                items: [
                  _buildNavItem(Icons.currency_exchange, Icons.currency_exchange_outlined, t('ratesTab'), 0),
                  _buildNavItem(Icons.grid_view_rounded, Icons.grid_view_outlined, t('goldTab'), 1),
                  _buildNavItem(Icons.calculate, Icons.calculate_outlined, t('calculatorTab'), 2),
                  _buildNavItem(Icons.settings, Icons.settings_outlined, t('settings'), 3),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
    int index,
  ) {
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: currentIndex == index
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          currentIndex == index ? activeIcon : inactiveIcon,
          size: 24,
        ),
      ),
      label: label,
    );
  }
}
