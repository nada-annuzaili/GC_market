import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}
class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  // المعرفات التجريبية من جوجل
  final String adUnitId = Platform.isAndroid
      ? 'ca-app-pub-3940256069004541/6300978111'
      : 'ca-app-pub-3940256069004541/2934735716';

  @override
  void initState() {
    super.initState();
    // زيادة التأخير لضمان استقرار الشبكة
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _loadAd();
    });
  }

  void _loadAd() {
    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      request: const AdRequest(),
      size: AdSize.banner, // العودة للحجم القياسي
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('BannerAd loaded successfully');
          setState(() {
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load: $err');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose(); // تنظيف الذاكرة
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoaded && _bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    }

    // إظهار مساحة رمادية أثناء التحميل أو عند الفشل لمساعدتك في المعاينة
    return Container(
      width: double.infinity,
      height: 50,
      color: Colors.grey.withOpacity(0.1),
      child: Center(
        child: Text(
          _bannerAd == null ? 'جاري التحميل...' : 'مساحة إعلانية (Error 3)',
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ),
    );
  }
}