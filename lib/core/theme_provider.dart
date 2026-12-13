import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

/// Custom theme extension exposing AF TUNNEL glow, gradient, and badge colors
/// through `Theme.of(context)` so UI widgets never hardcode colors.
@immutable
class AfTunnelTheme extends ThemeExtension<AfTunnelTheme> {
  const AfTunnelTheme({
    required this.isAstaDark,
    required this.glowColor,
    required this.cardBackground,
    required this.cardElevatedBackground,
    required this.textPrimary,
    required this.textSecondary,
    required this.goldAccent,
    required this.headerGradient,
    required this.terminalBackground,
    required this.terminalBorder,
    required this.checkmarkColor,
    required this.magicLabel,
    required this.heroAssetPath,
  });

  final bool isAstaDark;
  final Color glowColor;
  final Color cardBackground;
  final Color cardElevatedBackground;
  final Color textPrimary;
  final Color textSecondary;
  final Color goldAccent;
  final LinearGradient headerGradient;
  final Color terminalBackground;
  final Color terminalBorder;
  final Color checkmarkColor;
  final String magicLabel;
  final String heroAssetPath;

  static const AfTunnelTheme asta = AfTunnelTheme(
    isAstaDark: true,
    glowColor: AppColors.astaRed,
    cardBackground: AppColors.astaCard,
    cardElevatedBackground: AppColors.astaCardElevated,
    textPrimary: AppColors.astaTextPrimary,
    textSecondary: AppColors.astaTextSecondary,
    goldAccent: AppColors.goldAccent,
    headerGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.astaHeaderStart, AppColors.astaHeaderEnd],
    ),
    terminalBackground: AppColors.terminalBlack,
    terminalBorder: AppColors.astaRed,
    checkmarkColor: AppColors.checkmarkGreen,
    magicLabel: AppStrings.astaModeLabel,
    heroAssetPath: AppStrings.astaHeroAsset,
  );

  static const AfTunnelTheme yuno = AfTunnelTheme(
    isAstaDark: false,
    glowColor: AppColors.yunoWindGreen,
    cardBackground: AppColors.yunoCard,
    cardElevatedBackground: AppColors.yunoCardElevated,
    textPrimary: AppColors.yunoTextPrimary,
    textSecondary: AppColors.yunoTextSecondary,
    goldAccent: AppColors.goldAccent,
    headerGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.yunoHeaderStart, AppColors.yunoHeaderEnd],
    ),
    terminalBackground: AppColors.terminalBlack,
    terminalBorder: AppColors.yunoWindGreen,
    checkmarkColor: AppColors.yunoWindGreenDeep,
    magicLabel: AppStrings.yunoModeLabel,
    heroAssetPath: AppStrings.yunoHeroAsset,
  );

  /// Helper to access [AfTunnelTheme] cleanly from any BuildContext.
  static AfTunnelTheme of(BuildContext context) {
    return Theme.of(context).extension<AfTunnelTheme>() ?? asta;
  }

  @override
  AfTunnelTheme copyWith({
    bool? isAstaDark,
    Color? glowColor,
    Color? cardBackground,
    Color? cardElevatedBackground,
    Color? textPrimary,
    Color? textSecondary,
    Color? goldAccent,
    LinearGradient? headerGradient,
    Color? terminalBackground,
    Color? terminalBorder,
    Color? checkmarkColor,
    String? magicLabel,
    String? heroAssetPath,
  }) {
    return AfTunnelTheme(
      isAstaDark: isAstaDark ?? this.isAstaDark,
      glowColor: glowColor ?? this.glowColor,
      cardBackground: cardBackground ?? this.cardBackground,
      cardElevatedBackground:
          cardElevatedBackground ?? this.cardElevatedBackground,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      goldAccent: goldAccent ?? this.goldAccent,
      headerGradient: headerGradient ?? this.headerGradient,
      terminalBackground: terminalBackground ?? this.terminalBackground,
      terminalBorder: terminalBorder ?? this.terminalBorder,
      checkmarkColor: checkmarkColor ?? this.checkmarkColor,
      magicLabel: magicLabel ?? this.magicLabel,
      heroAssetPath: heroAssetPath ?? this.heroAssetPath,
    );
  }

  @override
  AfTunnelTheme lerp(ThemeExtension<AfTunnelTheme>? other, double t) {
    if (other is! AfTunnelTheme) return this;
    return AfTunnelTheme(
      isAstaDark: t < 0.5 ? isAstaDark : other.isAstaDark,
      glowColor: Color.lerp(glowColor, other.glowColor, t) ?? glowColor,
      cardBackground:
          Color.lerp(cardBackground, other.cardBackground, t) ?? cardBackground,
      cardElevatedBackground: Color.lerp(
            cardElevatedBackground,
            other.cardElevatedBackground,
            t,
          ) ??
          cardElevatedBackground,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t) ?? goldAccent,
      headerGradient:
          LinearGradient.lerp(headerGradient, other.headerGradient, t) ??
              headerGradient,
      terminalBackground:
          Color.lerp(terminalBackground, other.terminalBackground, t) ??
              terminalBackground,
      terminalBorder:
          Color.lerp(terminalBorder, other.terminalBorder, t) ?? terminalBorder,
      checkmarkColor:
          Color.lerp(checkmarkColor, other.checkmarkColor, t) ?? checkmarkColor,
      magicLabel: t < 0.5 ? magicLabel : other.magicLabel,
      heroAssetPath: t < 0.5 ? heroAssetPath : other.heroAssetPath,
    );
  }
}

/// Manages switching and persisting Asta (Dark) and Yuno (Light) themes.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({bool isAstaDark = true}) : _isAstaDark = isAstaDark {
    _loadSavedTheme();
  }

  bool _isAstaDark;

  bool get isAstaDark => _isAstaDark;
  bool get isYunoLight => !_isAstaDark;
  ThemeMode get themeMode => _isAstaDark ? ThemeMode.dark : ThemeMode.light;
  ThemeData get currentTheme => _isAstaDark ? astaDarkTheme : yunoLightTheme;

  /// Asta Dark Mode ThemeData (Default).
  static ThemeData get astaDarkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.astaBackground,
      primaryColor: AppColors.astaRed,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.astaRed,
        secondary: AppColors.goldAccent,
        surface: AppColors.astaCard,
        onPrimary: AppColors.astaTextPrimary,
        onSecondary: AppColors.astaBackground,
        onSurface: AppColors.astaTextPrimary,
        error: AppColors.astaRed,
      ),
      cardColor: AppColors.astaCard,
      dividerColor: AppColors.astaRed.withOpacity(0.35),
      iconTheme: const IconThemeData(color: AppColors.astaTextPrimary),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.astaTextPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
        titleLarge: TextStyle(
          color: AppColors.astaTextPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.astaTextPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.astaTextPrimary),
        bodyMedium: TextStyle(color: AppColors.astaTextSecondary),
        labelSmall: TextStyle(
          color: AppColors.astaTextSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.astaBackground,
        selectedItemColor: AppColors.astaRed,
        unselectedItemColor: AppColors.astaTextSecondary,
        type: BottomNavigationBarType.fixed,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AfTunnelTheme.asta,
      ],
    );
  }

  /// Yuno Light Mode ThemeData.
  static ThemeData get yunoLightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.yunoBackground,
      primaryColor: AppColors.yunoWindGreen,
      colorScheme: const ColorScheme.light(
        primary: AppColors.yunoWindGreenDeep,
        secondary: AppColors.goldAccent,
        surface: AppColors.yunoCard,
        onPrimary: AppColors.yunoTextPrimary,
        onSecondary: AppColors.yunoTextPrimary,
        onSurface: AppColors.yunoTextPrimary,
        error: AppColors.astaRed,
      ),
      cardColor: AppColors.yunoCard,
      dividerColor: AppColors.yunoWindGreen.withOpacity(0.5),
      iconTheme: const IconThemeData(color: AppColors.yunoTextPrimary),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.yunoTextPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
        titleLarge: TextStyle(
          color: AppColors.yunoTextPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.yunoTextPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.yunoTextPrimary),
        bodyMedium: TextStyle(color: AppColors.yunoTextSecondary),
        labelSmall: TextStyle(
          color: AppColors.yunoTextSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.yunoCard,
        selectedItemColor: AppColors.yunoWindGreenDeep,
        unselectedItemColor: AppColors.yunoTextSecondary,
        type: BottomNavigationBarType.fixed,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AfTunnelTheme.yuno,
      ],
    );
  }

  /// Toggles between Asta Dark Mode and Yuno Light Mode.
  Future<void> toggleTheme() async {
    _isAstaDark = !_isAstaDark;
    notifyListeners();
    await _saveTheme(_isAstaDark);
  }

  /// Explicitly sets Asta Dark Mode (`true`) or Yuno Light Mode (`false`).
  Future<void> setAstaDark(bool value) async {
    if (_isAstaDark == value) return;
    _isAstaDark = value;
    notifyListeners();
    await _saveTheme(_isAstaDark);
  }

  Future<void> _loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(AppStrings.themeStorageKey);
      if (saved != null && saved != _isAstaDark) {
        _isAstaDark = saved;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('ThemeProvider load error: $e');
    }
  }

  Future<void> _saveTheme(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppStrings.themeStorageKey, value);
    } catch (e) {
      debugPrint('ThemeProvider save error: $e');
    }
  }
}
