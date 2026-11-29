import 'package:fclub/core/constants/my_color.dart';
import 'package:flutter/material.dart';

/// Centralized theme tokens extending [ThemeData] so every feature shares
/// the same light and dark palette as [SettingsScreen].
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
    violetAccent: MyColor.violetSubtle,
    heroStart: MyColor.primary.withValues(alpha: 0.12),
    heroEnd: MyColor.secondary.withValues(alpha: 0.05),
    heroBorder: MyColor.primary.withValues(alpha: 0.18),
    heroOrbPrimary: MyColor.primary.withValues(alpha: 0.08),
    heroOrbSecondary: MyColor.secondary.withValues(alpha: 0.06),
    heroInnerSurface: MyColor.surfaceContainerLowest.withValues(alpha: 0.85),
    heroInnerBorder: MyColor.outlineVariant.withValues(alpha: 0.55),
    heroPillBackground: MyColor.primary.withValues(alpha: 0.12),
    heroPillBorder: MyColor.primary.withValues(alpha: 0.22),
    heroTrackBackground: MyColor.primary.withValues(alpha: 0.14),
  );

  factory AppThemeColors.dark() => AppThemeColors(
    isDark: true,
    primary: MyColor.primary,
    secondary: MyColor.secondaryFixedDim,
    tertiary: MyColor.tertiary,
    success: MyColor.success,
    warning: MyColor.warning,
    danger: MyColor.darkError,
    violetAccent: MyColor.violetOnDark,
    heroStart: MyColor.primary.withValues(alpha: 0.24),
    heroEnd: MyColor.secondary.withValues(alpha: 0.10),
    heroBorder: MyColor.primary.withValues(alpha: 0.34),
    heroOrbPrimary: MyColor.primary.withValues(alpha: 0.12),
    heroOrbSecondary: MyColor.secondary.withValues(alpha: 0.10),
    heroInnerSurface: MyColor.darkSurfaceContainerHigh.withValues(alpha: 0.78),
    heroInnerBorder: MyColor.darkOutlineVariant,
    heroPillBackground: MyColor.primary.withValues(alpha: 0.22),
    heroPillBorder: MyColor.primary.withValues(alpha: 0.34),
    heroTrackBackground: MyColor.primary.withValues(alpha: 0.24),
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

  LinearGradient get actionGradient => const LinearGradient(
    colors: [MyColor.primary, MyColor.onPrimaryFixedVariant],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  BoxDecoration heroDecoration({BorderRadius? borderRadius}) => BoxDecoration(
    gradient: heroGradient,
    borderRadius: borderRadius ?? BorderRadius.circular(24),
    border: Border.all(color: heroBorder),
  );

  static const List<List<Color>> avatarGradients = [
    [MyColor.primary, MyColor.onPrimaryFixedVariant],
    [MyColor.secondary, MyColor.onSecondaryFixedVariant],
    [MyColor.tertiary, MyColor.error],
    [MyColor.success, MyColor.onSecondaryFixedVariant],
    [MyColor.warning, MyColor.tertiary],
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
