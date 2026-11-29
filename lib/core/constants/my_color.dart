import 'package:flutter/material.dart';

/// Unified Color System inspired by quran_for_all:
/// - Light: Cool Pearl canvas (#F6F7FC), Royal Indigo Brand (#625BF6),
///          Electric Cyan (#08AFCB), Violet (#8B5CF6), Coral (#E94D8C)
/// - Dark:  Midnight Navy (#070C18), Royal Indigo Lift (#5263A7),
///          Antique Gold (#E5C46F / #B98732), Deep Emerald (#68C7B5 / #177A6B)
class MyColor {
  static const Color logBackColor = Color(0xFF070C18);
  static const Color logGradient1Color = Color(0xFF625BF6);
  static const Color logGradient2Color = Color(0xFF352777);
  static const Color logGradient3Color = Color(0xFF08AFCB);

  // ─── Base ───────────────────────────────────────────────
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // ─── Neutral Scale (Cool Pearl → Midnight Slate) ────────
  static const Color gray25 = Color(0xFFFCFCFF);
  static const Color gray50 = Color(0xFFF6F7FC);
  static const Color gray100 = Color(0xFFF0F2FA);
  static const Color gray200 = Color(0xFFE2E5F0);
  static const Color gray300 = Color(0xFFCCD1E0);
  static const Color gray400 = Color(0xFF8A93AA);
  static const Color gray500 = Color(0xFF59627A);
  static const Color gray600 = Color(0xFF344057);
  static const Color gray700 = Color(0xFF29364D);
  static const Color gray800 = Color(0xFF1D2941);
  static const Color gray900 = Color(0xFF15182B);

  // ─── Semantic ───────────────────────────────────────────
  static const Color error = Color(0xFFD43D55);
  static const Color errorContainer = Color(0xFFFFF1F1);
  static const Color onErrorContainer = Color(0xFF5F1120);

  static const Color warning = Color(0xFFC67A05);
  static const Color success = Color(0xFF168F68);
  static const Color info = Color(0xFF496AA8);

  // ─── Primary — Royal Indigo Brand ───────────────────────
  static const Color primary = Color(0xFF625BF6);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFECEBFE);
  static const Color onPrimaryContainer = Color(0xFF28227A);
  static const Color primaryFixed = Color(0xFFF4F3FF);
  static const Color primaryFixedDim = Color(0xFF5263A7); // Dark royal-indigo lift
  static const Color onPrimaryFixed = Color(0xFF11163F); // Hero start
  static const Color onPrimaryFixedVariant = Color(0xFF352777); // Hero middle

  // ─── Secondary — Electric Cyan (Light) / Antique Gold (Dark)
  static const Color secondary = Color(0xFF08AFCB);
  static const Color onSecondary = Color(0xFF001F25);
  static const Color secondaryContainer = Color(0xFFE0F7FA);
  static const Color onSecondaryContainer = Color(0xFF075465);
  static const Color secondaryFixed = Color(0xFFFBF3DE);
  static const Color secondaryFixedDim = Color(0xFFE5C46F); // Dark antique gold
  static const Color onSecondaryFixed = Color(0xFF090F20); // Midnight dark
  static const Color onSecondaryFixedVariant = Color(0xFFB98732); // Gold base

  // ─── Tertiary — Coral (Light) / Emerald (Dark) ──────────
  static const Color tertiary = Color(0xFFE94D8C);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFCE8F1);
  static const Color onTertiaryContainer = Color(0xFF54102E);

  static const Color emerald = Color(0xFF177A6B);
  static const Color emeraldLight = Color(0xFF68C7B5);
  static const Color emeraldDark = Color(0xFF0C554B);
  static const Color emeraldSuccessDark = Color(0xFF27866F);

  // ─── Light Surface (Cool Pearl) ─────────────────────────
  static const Color surface = Color(0xFFF6F7FC);
  static const Color onSurface = Color(0xFF15182B);
  static const Color surfaceDim = Color(0xFFE2E5F0);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFFCFCFF);
  static const Color surfaceContainer = Color(0xFFF0F2FA);
  static const Color surfaceContainerHigh = Color(0xFFE8EBF6);
  static const Color surfaceContainerHighest = Color(0xFFE2E5F0);
  static const Color onSurfaceVariant = Color(0xFF59627A);

  // ─── Light Outline ──────────────────────────────────────
  static const Color outline = Color(0xFFCCD1E0);
  static const Color outlineVariant = Color(0xFFE2E5F0);

  // ─── Dark Surface (Midnight Ink & Warm Ivory) ───────────
  static const Color darkSurface = Color(0xFF070C18); // darkScaffold
  static const Color darkSurfaceMid = Color(0xFF10182A); // MyColors.darkSurface
  static const Color darkOnSurface = Color(0xFFF5F0E7); // darkTextPrimary
  static const Color darkSurfaceDim = Color(0xFF050912);
  static const Color darkSurfaceBright = Color(0xFF1D2941);
  static const Color darkSurfaceContainerLowest = Color(0xFF070C18);
  static const Color darkSurfaceContainerLow = Color(0xFF131D31);
  static const Color darkSurfaceContainer = Color(0xFF182339);
  static const Color darkSurfaceContainerHigh = Color(0xFF1D2941); // darkCardFill
  static const Color darkSurfaceContainerHighest = Color(0xFF23304A);
  static const Color darkOnSurfaceVariant = Color(0xFFC1BAAD); // darkTextSecondary

  // ─── Dark Outline ───────────────────────────────────────
  static const Color darkOutline = Color(0xFF344057); // darkDivider
  static const Color darkOutlineVariant = Color(0xFF29364D);

  // ─── Dark Semantic ──────────────────────────────────────
  static const Color darkError = Color(0xFFE06C7A);
  static const Color darkErrorBase = Color(0xFFB83B4A);
  static const Color darkErrorContainer = Color(0xFF4A1822);
  static const Color darkOnErrorContainer = Color(0xFFFFD8DD);

  // ─── Accent Glows ───────────────────────────────────────
  static const Color violetGlow = Color(0xFF8B5CF6);
  static const Color violetSubtle = Color(0xFF625BF6);
  static const Color violetOnDark = Color(0xFFE5C46F); // Antique gold on dark
  static const Color cyanGlow = Color(0xFF08AFCB);

  // ─── MaterialColor for primary ──────────────────────────
  static const MaterialColor primaryMaterial =
      MaterialColor(_primaryValue, <int, Color>{
        50: Color(0xFFF4F3FF),
        100: Color(0xFFECEBFE),
        200: Color(0xFFC7C4FD),
        300: Color(0xFFA29DFB),
        400: Color(0xFF817BF8),
        500: Color(_primaryValue),
        600: Color(0xFF4F46E5),
        700: Color(0xFF3E35C4),
        800: Color(0xFF352777),
        900: Color(0xFF11163F),
      });
  static const int _primaryValue = 0xFF625BF6;

  static const MaterialColor primaryAccent =
      MaterialColor(_primaryAccentValue, <int, Color>{
        100: Color(0xFFC4B5FD),
        200: Color(_primaryAccentValue),
        400: Color(0xFF7C3AED),
        700: Color(0xFF352777),
      });
  static const int _primaryAccentValue = 0xFF8B5CF6;

  // ─── Convenience getters (theme-aware) ──────────────────
  static Color adaptiveSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSurface
      : surface;

  static Color adaptiveOnSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkOnSurface
      : onSurface;

  /// Primary accent adjusted for readability in both modes
  static Color adaptiveViolet(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? violetOnDark
      : violetSubtle;
}
