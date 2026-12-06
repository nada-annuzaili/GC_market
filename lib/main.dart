import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gcmarket/observers/ad_navigator_observer.dart';
import 'package:gcmarket/services/ad_manager.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import 'core/api/api_proxy.dart';
import 'core/firebase/firebase_service.dart';
import 'core/localization/app_text.dart';
import 'core/theme/app_theme.dart';
import 'features/gold/gold_provider.dart';
import 'features/rates/rates_provider.dart';
import 'features/settings/settings_provider.dart';
import 'features/splash/splash_screen.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: 'assets/.env');
    debugPrint('dotenv loaded');
  } catch (e) {
    debugPrint('dotenv load failed (continuing): $e');
  }

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    debugPrint('Firebase core initialized');
  } catch (e) {
    debugPrint('Firebase core init failed (continuing): $e');
  }

  ApiProxy.instance.initialize();
  InterstitialAdManager().init();

  runApp(const MyApp());
  unawaited(_initializeDeferredStartupServices());
}

Future<void> _initializeDeferredStartupServices() async {
  // Keep launch independent from network by moving non-critical init off the critical path.
  try {
    await MobileAds.instance.initialize();
    debugPrint('Google Mobile Ads initialized (deferred)');
  } catch (e) {
    debugPrint('Google Mobile Ads deferred init error: $e');
  }

  try {
    await FirebaseService.instance.initialize();
  } catch (e) {
    debugPrint('Firebase deferred init error: $e');
  }

  try {
    await FirebaseService.instance.signInAnonymously();
  } catch (e) {
    debugPrint('Anonymous sign-in deferred error: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RatesProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => GoldProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            navigatorKey: appNavigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'Gold & Currency',
            locale: Locale(settings.languageCode),
            supportedLocales: AppText.supportedLanguages
                .map((lang) => Locale(lang['code']!))
                .toList(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
            navigatorObservers: [
              FirebaseService.analyticsObserver,
              AdNavigatorObserver(),
            ],
          );
        },
      ),
    );
  }
}
