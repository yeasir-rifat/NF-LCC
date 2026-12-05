import 'package:flutter/material.dart';

// Premium dark theme from README §7.
class AppColors {
  static const bgTop = Color(0xFF07120D);
  static const bgBottom = Color(0xFF17402C);
  static const lime = Color(0xFFD8F77F);
  static const limeDeep = Color(0xFFA6D447);
  static const gold = Color(0xFFD9C27A);
  static const text = Color(0xFFF4F1E8);
  static const card = Color(0x1AFFFFFF);
  static const danger = Color(0xFFFFB4A2);
}

ThemeData buildTheme(Locale locale) {
  // Kalpurush for Bangla; Inter for Latin text and digits in English mode.
  final family = locale.languageCode == 'bn' ? 'Kalpurush' : 'Inter';
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: family,
    fontFamilyFallback: const ['Kalpurush', 'Inter'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.limeDeep,
      brightness: Brightness.dark,
      primary: AppColors.lime,
      onPrimary: AppColors.bgTop,
      secondary: AppColors.gold,
      surface: AppColors.bgTop,
      onSurface: AppColors.text,
    ),
    scaffoldBackgroundColor: Colors.transparent,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.bgTop,
        minimumSize: const Size.fromHeight(60),
        textStyle: TextStyle(fontFamily: family, fontSize: 20, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    ),
  );
}

/// Gradient page background used by every screen.
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgTop, AppColors.bgBottom],
          ),
        ),
        child: child,
      );
}
