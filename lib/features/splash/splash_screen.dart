import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../core/home/home_screen.dart';
import '../../core/localization/app_text.dart';
import '../../core/firebase/firebase_service.dart';
import '../../features/rates/rates_provider.dart';
import '../../features/settings/settings_provider.dart';
import '../../features/gold/gold_provider.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;

  String _loadingText = '';
  double _progress = 0.0;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();

    FirebaseService.instance.logScreenView(
      screenName: 'SplashScreen',
      screenClass: 'SplashScreen',
    );

    _startLoadingSequence();
  }

  void _setupAnimations() {
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _mainController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _mainController.forward();
  }

  Future<void> _startLoadingSequence() async {
    final settings = context.read<SettingsProvider>();
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);

    unawaited(_warmUpDataInBackground());

    final steps = [
      (t('initializingApp'), 0.35),
      (t('loadingSettings'), 0.6),
      (t('almostReady'), 0.8),
      (t('almostReady'), 1.0),
    ];

    for (final step in steps) {
      await Future.delayed(const Duration(milliseconds: 180));
      if (mounted) {
        setState(() {
          _loadingText = step.$1;
          _progress = step.$2;
        });
      }
    }

    _navigateToNextScreen();
  }

  Future<void> _warmUpDataInBackground() async {
    try {
      final settings = context.read<SettingsProvider>();
      final rates = context.read<RatesProvider>();
      final gold = context.read<GoldProvider>();

      // Best-effort warm-up only: never block splash navigation on network.
      await rates.loadFavoritesFromFirestore().timeout(const Duration(seconds: 5));
      unawaited(rates.fetchRates());
      unawaited(
        gold.refresh(baseCurrency: settings.baseCurrency, ratesProvider: rates),
      );
    } catch (e) {
      debugPrint('Splash load error: $e');
    }
  }

  void _navigateToNextScreen() async {
    if (_isNavigating) return;
    _isNavigating = true;
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (context, anim, _) =>
            hasSeenOnboarding ? const HomeScreen() : const OnboardingScreen(),
        transitionsBuilder: (context, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final lang = settings.languageCode;
    String t(String key) => AppText.tr(lang, key);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background gradient (brand colors) ──────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [AppColors.darkBackground, AppColors.darkEmerald]
                    : [AppColors.lightBackground, AppColors.lightEmerald],
              ),
            ),
          ),

          // ── Ambient glow top-right ───────────────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: _AmbientGlow(
              color: AppColors.primary.withOpacity(isDark ? 0.15 : 0.12),
              size: 280,
            ),
          ),

          // ── Ambient glow bottom-left ─────────────────────────────────────
          Positioned(
            bottom: -60,
            left: -40,
            child: _AmbientGlow(
              color: AppColors.gold.withOpacity(isDark ? 0.12 : 0.08),
              size: 220,
            ),
          ),

          // ── Main content ─────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),

                // Logo
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) => FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: child,
                    ),
                  ),
                  child: _buildLogo(isDark),
                ),

                const SizedBox(height: 36),

                // App name & tagline
                AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) => FadeTransition(
                    opacity: _fadeAnimation,
                    child: child,
                  ),
                  child: _buildTitles(isDark, t),
                ),

                const Spacer(flex: 2),

                // Loading section
                _buildLoadingSection(isDark, size),

                const Spacer(flex: 1),

                // Version
                Text(
                  "v1.0.0",
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withOpacity(0.2)
                        : Colors.black.withOpacity(0.2),
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(bool isDark) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) => Transform.scale(
        scale: _pulseAnimation.value,
        child: child,
      ),
      child: Container(
        width: 130,
        height: 130,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.45),
              blurRadius: 40,
              offset: const Offset(0, 16),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.15),
              blurRadius: 1,
              offset: const Offset(-2, -2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Subtle inner glow
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/cg-prices.png',
                width: 80,
                height: 80,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.currency_exchange_rounded,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitles(bool isDark, String Function(String) t) {
    return Column(
      children: [
        // Main title
        Text(
          'GC MARKET',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            letterSpacing: 5,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        const SizedBox(height: 10),
        // Gold accent line
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 2,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.transparent, AppColors.gold],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.goldGradientStart, AppColors.goldGradientEnd],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${t('goldPrices')} & ${t('exchangeRates')}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 30,
              height: 2,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.gold, Colors.transparent],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Gold & Currency Prices',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSection(bool isDark, Size size) {
    final trackColor = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.07);
    final textColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Column(
        children: [
          // Progress bar
          Stack(
            children: [
              // Track
              Container(
                height: 4,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              // Fill
              AnimatedContainer(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeInOut,
                height: 4,
                width: (size.width - 96) * _progress,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Loading text
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                FadeTransition(opacity: anim, child: child),
            child: Text(
              _loadingText,
              key: ValueKey(_loadingText),
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Ambient Glow Widget
// ─────────────────────────────────────────────────────────────────────────────
class _AmbientGlow extends StatelessWidget {
  final Color color;
  final double size;

  const _AmbientGlow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: size * 0.5, spreadRadius: size * 0.3),
        ],
      ),
    );
  }
}
