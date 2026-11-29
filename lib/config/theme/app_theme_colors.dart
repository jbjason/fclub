import 'package:fclub/core/constants/my_color.dart';
import 'package:flutter/material.dart';

/// Centralized theme tokens aligned with quran_for_all's dual palette:
/// - Light: Cool Pearl canvas with Royal Indigo, Violet, Cyan, and Coral accents
/// - Dark: Midnight Navy surfaces with Royal Indigo, Antique Gold, and Emerald accents
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.isDark,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.violetAccent,
    required this.heroStart,
    required this.heroEnd,
    required this.heroBorder,
    required this.heroOrbPrimary,
    required this.heroOrbSecondary,
    required this.heroInnerSurface,
    required this.heroInnerBorder,
    required this.heroPillBackground,
    required this.heroPillBorder,
    required this.heroTrackBackground,
  });

  factory AppThemeColors.light() => AppThemeColors(
    isDark: false,
    primary: MyColor.primary,
    secondary: MyColor.secondary,
    tertiary: MyColor.tertiary,
    success: MyColor.success,
    warning: MyColor.warning,
    danger: MyColor.error,
    violetAccent: MyColor.violetGlow,
    heroStart: MyColor.primary.withValues(alpha: 0.13),
    heroEnd: MyColor.secondary.withValues(alpha: 0.06),
    heroBorder: MyColor.primary.withValues(alpha: 0.20),
    heroOrbPrimary: MyColor.violetGlow.withValues(alpha: 0.10),
    heroOrbSecondary: MyColor.secondary.withValues(alpha: 0.08),
    heroInnerSurface: MyColor.surfaceContainerLow.withValues(alpha: 0.90),
    heroInnerBorder: MyColor.outlineVariant,
    heroPillBackground: MyColor.primary.withValues(alpha: 0.11),
    heroPillBorder: MyColor.primary.withValues(alpha: 0.24),
    heroTrackBackground: MyColor.primary.withValues(alpha: 0.14),
  );

  factory AppThemeColors.dark() => AppThemeColors(
    isDark: true,
    primary: MyColor.primaryFixedDim, // #5263A7 Royal Indigo Lift
    secondary: MyColor.secondaryFixedDim, // #E5C46F Antique Gold
    tertiary: MyColor.emeraldLight, // #68C7B5 Emerald Light
    success: MyColor.emeraldLight, // #68C7B5 readable emerald on midnight
    warning: MyColor.secondaryFixedDim, // #E5C46F Antique Gold
    danger: MyColor.darkError,
    violetAccent: MyColor.violetOnDark, // #E5C46F Antique Gold accent
    heroStart: MyColor.primaryFixedDim.withValues(alpha: 0.28),
    heroEnd: MyColor.emerald.withValues(alpha: 0.16),
    heroBorder: MyColor.primaryFixedDim.withValues(alpha: 0.42),
    heroOrbPrimary: MyColor.primaryFixedDim.withValues(alpha: 0.16),
    heroOrbSecondary: MyColor.secondaryFixedDim.withValues(alpha: 0.11),
    heroInnerSurface: MyColor.darkSurfaceContainerHigh.withValues(alpha: 0.84),
    heroInnerBorder: MyColor.darkOutlineVariant,
    heroPillBackground: MyColor.primaryFixedDim.withValues(alpha: 0.24),
    heroPillBorder: MyColor.primaryFixedDim.withValues(alpha: 0.38),
    heroTrackBackground: MyColor.primaryFixedDim.withValues(alpha: 0.26),
  );

  final bool isDark;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color success;
  final Color warning;
  final Color danger;
  final Color violetAccent;
  final Color heroStart;
  final Color heroEnd;
  final Color heroBorder;
  final Color heroOrbPrimary;
  final Color heroOrbSecondary;
  final Color heroInnerSurface;
  final Color heroInnerBorder;
  final Color heroPillBackground;
  final Color heroPillBorder;
  final Color heroTrackBackground;

  LinearGradient get heroGradient => LinearGradient(
    colors: [heroStart, heroEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get actionGradient => LinearGradient(
    colors: isDark
        ? const [Color(0xFF18223D), Color(0xFF5263A7)]
        : const [Color(0xFF352777), Color(0xFF625BF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  BoxDecoration heroDecoration({BorderRadius? borderRadius}) => BoxDecoration(
    gradient: heroGradient,
    borderRadius: borderRadius ?? BorderRadius.circular(24),
    border: Border.all(color: heroBorder),
  );

  static const List<List<Color>> avatarGradients = [
    [Color(0xFF352777), MyColor.primary],
    [MyColor.secondary, MyColor.onSecondaryContainer],
    [MyColor.emeraldLight, MyColor.emerald],
    [MyColor.secondaryFixedDim, MyColor.onSecondaryFixedVariant],
    [MyColor.tertiary, MyColor.error],
  ];

  static AppThemeColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppThemeColors>() ??
        (theme.brightness == Brightness.dark
            ? AppThemeColors.dark()
            : AppThemeColors.light());
  }

  @override
  AppThemeColors copyWith({
    bool? isDark,
    Color? primary,
    Color? secondary,
    Color? tertiary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? violetAccent,
    Color? heroStart,
    Color? heroEnd,
    Color? heroBorder,
    Color? heroOrbPrimary,
    Color? heroOrbSecondary,
    Color? heroInnerSurface,
    Color? heroInnerBorder,
    Color? heroPillBackground,
    Color? heroPillBorder,
    Color? heroTrackBackground,
  }) {
    return AppThemeColors(
      isDark: isDark ?? this.isDark,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      tertiary: tertiary ?? this.tertiary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      violetAccent: violetAccent ?? this.violetAccent,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroBorder: heroBorder ?? this.heroBorder,
      heroOrbPrimary: heroOrbPrimary ?? this.heroOrbPrimary,
      heroOrbSecondary: heroOrbSecondary ?? this.heroOrbSecondary,
      heroInnerSurface: heroInnerSurface ?? this.heroInnerSurface,
      heroInnerBorder: heroInnerBorder ?? this.heroInnerBorder,
      heroPillBackground: heroPillBackground ?? this.heroPillBackground,
      heroPillBorder: heroPillBorder ?? this.heroPillBorder,
      heroTrackBackground: heroTrackBackground ?? this.heroTrackBackground,
    );
  }

  @override
  AppThemeColors lerp(covariant ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      tertiary: Color.lerp(tertiary, other.tertiary, t) ?? tertiary,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      violetAccent:
          Color.lerp(violetAccent, other.violetAccent, t) ?? violetAccent,
      heroStart: Color.lerp(heroStart, other.heroStart, t) ?? heroStart,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t) ?? heroEnd,
      heroBorder: Color.lerp(heroBorder, other.heroBorder, t) ?? heroBorder,
      heroOrbPrimary:
          Color.lerp(heroOrbPrimary, other.heroOrbPrimary, t) ?? heroOrbPrimary,
      heroOrbSecondary:
          Color.lerp(heroOrbSecondary, other.heroOrbSecondary, t) ??
          heroOrbSecondary,
      heroInnerSurface:
          Color.lerp(heroInnerSurface, other.heroInnerSurface, t) ??
          heroInnerSurface,
      heroInnerBorder:
          Color.lerp(heroInnerBorder, other.heroInnerBorder, t) ??
          heroInnerBorder,
      heroPillBackground:
          Color.lerp(heroPillBackground, other.heroPillBackground, t) ??
          heroPillBackground,
      heroPillBorder:
          Color.lerp(heroPillBorder, other.heroPillBorder, t) ?? heroPillBorder,
      heroTrackBackground:
          Color.lerp(heroTrackBackground, other.heroTrackBackground, t) ??
          heroTrackBackground,
    );
  }
}

extension AppThemeContextExtension on BuildContext {
  AppThemeColors get appColors => AppThemeColors.of(this);
}
