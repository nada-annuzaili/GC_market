import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class CustomThemeColors extends ThemeExtension<CustomThemeColors> {
  final Gradient goldCardGradient;

  const CustomThemeColors({required this.goldCardGradient});

  @override
  CustomThemeColors copyWith({Gradient? goldCardGradient}) {
    return CustomThemeColors(
      goldCardGradient: goldCardGradient ?? this.goldCardGradient,
    );
  }

  @override
  CustomThemeColors lerp(ThemeExtension<CustomThemeColors>? other, double t) {
    if (other is! CustomThemeColors) return this;
    return t < 0.5 ? this : other;
  }
}

class AppColors {
  static const Color primary = Color(0xFF243B7A);
  static const Color primaryDark = Color(0xFF1A2A57);
  static const Color primaryLight = Color(0xFF7B8FC9);
  static const Color lightMint = Color(0xFFE8EEFF);
  static const Color darkMint = Color(0xFF1A2544);
  static const Color lightEmerald = lightMint;
  static const Color darkEmerald = darkMint;

  static const Color gold = Color(0xFFC79A2B);
  static const Color goldLight = Color(0xFFC8A861);
  static const Color goldGradientStart = Color(0xFFB8861B);
  static const Color goldGradientEnd = Color(0xFFD8B465);

  static const Color lightBackground = Color(0xFFF4F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF5B6475);
  static const Color lightBorder = Color(0xFFD9DFEE);

  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1A2335);
  static const Color darkSurface2 = Color(0xFF222E44);
  static const Color darkText = Color(0xFFE7ECF8);
  static const Color darkTextSecondary = Color(0xFFB3BCD0);
  static const Color darkBorder = Color(0xFF384762);

  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
}

final _textTheme = GoogleFonts.outfitTextTheme(
  const TextTheme(
    displayLarge: TextStyle(fontWeight: FontWeight.w700),
    displayMedium: TextStyle(fontWeight: FontWeight.w700),
    displaySmall: TextStyle(fontWeight: FontWeight.w700),
    headlineLarge: TextStyle(fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(fontWeight: FontWeight.w700),
    headlineSmall: TextStyle(fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontWeight: FontWeight.w600),
    titleSmall: TextStyle(fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontWeight: FontWeight.w500),
    bodyMedium: TextStyle(fontWeight: FontWeight.w500),
    bodySmall: TextStyle(fontWeight: FontWeight.w500),
    labelLarge: TextStyle(fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontWeight: FontWeight.w600),
    labelSmall: TextStyle(fontWeight: FontWeight.w600),
  ),
);

final _lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryContainer: AppColors.lightMint,
  onPrimaryContainer: AppColors.primaryDark,
  secondary: AppColors.gold,
  onSecondary: AppColors.lightText,
  secondaryContainer: const Color(0xFFFFF4DB),
  onSecondaryContainer: const Color(0xFF5C430D),
  tertiary: const Color(0xFF2563EB),
  onTertiary: Colors.white,
  error: AppColors.error,
  onError: Colors.white,
  surface: AppColors.lightSurface,
  onSurface: AppColors.lightText,
  surfaceContainerHighest: const Color(0xFFF2F4F7),
  onSurfaceVariant: AppColors.lightTextSecondary,
  outline: AppColors.lightBorder,
);

final _darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: AppColors.primaryLight,
  onPrimary: AppColors.darkBackground,
  primaryContainer: AppColors.darkMint,
  onPrimaryContainer: AppColors.primaryLight,
  secondary: AppColors.goldLight,
  onSecondary: AppColors.darkBackground,
  secondaryContainer: const Color(0xFF4A380F),
  onSecondaryContainer: AppColors.goldLight,
  tertiary: const Color(0xFF60A5FA),
  onTertiary: AppColors.darkBackground,
  error: const Color(0xFFF87171),
  onError: AppColors.darkBackground,
  surface: AppColors.darkSurface,
  onSurface: AppColors.darkText,
  surfaceContainerHighest: AppColors.darkSurface2,
  onSurfaceVariant: AppColors.darkTextSecondary,
  outline: AppColors.darkBorder,
);

ThemeData _buildTheme(ColorScheme colorScheme) {
  final isDark = colorScheme.brightness == Brightness.dark;
  final navShadow = isDark
      ? Colors.black.withOpacity(0.28)
      : const Color(0xFF0F172A).withOpacity(0.08);

  return ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    textTheme: _textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: colorScheme.onPrimary),
      titleTextStyle: _textTheme.titleLarge?.copyWith(
        color: colorScheme.onPrimary,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outline.withOpacity(0.55), width: 0.8),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
      elevation: 10,
      type: BottomNavigationBarType.fixed,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
      ),
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
    ),
    dividerTheme: DividerThemeData(color: colorScheme.outline, thickness: 0.8),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? const Color(0xFF1F2937) : const Color(0xFF1D2939),
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colorScheme.primary
            : (isDark ? AppColors.darkTextSecondary : Colors.white),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colorScheme.primary.withOpacity(0.45)
            : colorScheme.outline.withOpacity(0.55),
      ),
    ),
    shadowColor: navShadow,
    extensions: const [
      CustomThemeColors(
        goldCardGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.goldGradientStart, AppColors.goldGradientEnd],
        ),
      ),
    ],
  );
}

final lightTheme = _buildTheme(_lightColorScheme);
final darkTheme = _buildTheme(_darkColorScheme);
