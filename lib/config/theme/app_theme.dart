import 'package:fclub/config/theme/app_theme_colors.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/core/constants/my_string.dart';
import 'package:flutter/cupertino.dart' as cupertino;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract class AppTheme {
  static final visualDensity = VisualDensity.adaptivePlatformDensity;

  // ─── Breakpoints ─────────────────────────────────────────
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= 600 && w < 1200;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  // ─── Responsive helpers ──────────────────────────────────
  static double responsiveTextScale(BuildContext context) {
    if (isMobile(context)) return 1.0;
    if (isTablet(context)) return 0.85;
    return 1.2;
  }

  static double responsiveSpacing(BuildContext context) {
    if (isMobile(context)) return 1.0;
    if (isTablet(context)) return 0.85;
    return 1.5;
  }

  static double tabletSizeMultiplier(BuildContext context) =>
      isTablet(context) ? 0.85 : 1.0;

  static double getResponsiveSize(
    BuildContext context,
    double mobileSize,
    double tabletSize,
    double desktopSize,
  ) {
    if (isMobile(context)) return mobileSize;
    if (isTablet(context)) return tabletSize * tabletSizeMultiplier(context);
    return desktopSize;
  }

  static double getResponsiveTextSize(
    BuildContext context,
    double mobileSize,
    double tabletSize,
    double desktopSize,
  ) {
    if (isMobile(context)) return mobileSize;
    if (isTablet(context)) return tabletSize;
    return desktopSize;
  }

  // ═══════════════════════════════════════════════════════════
  //  LIGHT THEME — Cool Pearl & Royal Indigo (quran_for_all)
  // ═══════════════════════════════════════════════════════════
  static ThemeData light(BuildContext context) => _buildTheme(
    context,
    isDark: false,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: MyColor.primary,
      onPrimary: MyColor.onPrimary,
      primaryContainer: MyColor.primaryContainer,
      onPrimaryContainer: MyColor.onPrimaryContainer,
      secondary: MyColor.secondary,
      onSecondary: MyColor.onSecondary,
      secondaryContainer: MyColor.secondaryContainer,
      onSecondaryContainer: MyColor.onSecondaryContainer,
      tertiary: MyColor.tertiary,
      onTertiary: MyColor.onTertiary,
      tertiaryContainer: MyColor.tertiaryContainer,
      onTertiaryContainer: MyColor.onTertiaryContainer,
      error: MyColor.error,
      onError: MyColor.onPrimary,
      errorContainer: MyColor.errorContainer,
      onErrorContainer: MyColor.onErrorContainer,
      surface: MyColor.surface,
      onSurface: MyColor.onSurface,
      surfaceContainerLowest: MyColor.surfaceContainerLowest,
      surfaceContainerLow: MyColor.surfaceContainerLow,
      surfaceContainer: MyColor.surfaceContainer,
      surfaceContainerHigh: MyColor.surfaceContainerHigh,
      surfaceContainerHighest: MyColor.surfaceContainerHighest,
      onSurfaceVariant: MyColor.onSurfaceVariant,
      outline: MyColor.outline,
      outlineVariant: MyColor.outlineVariant,
      shadow: Color(0xFF202650),
      scrim: MyColor.black,
      inverseSurface: MyColor.onSurface,
      onInverseSurface: MyColor.surfaceBright,
      inversePrimary: MyColor.primaryFixedDim,
      surfaceTint: Colors.transparent,
    ),
  );

  // ═══════════════════════════════════════════════════════════
  //  DARK THEME — Midnight Navy, Antique Gold & Emerald
  // ═══════════════════════════════════════════════════════════
  static ThemeData dark(BuildContext context) => _buildTheme(
    context,
    isDark: true,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: MyColor.primaryFixedDim,
      onPrimary: MyColor.darkOnSurface,
      primaryContainer: MyColor.onPrimaryFixed,
      onPrimaryContainer: MyColor.darkOnSurface,
      secondary: MyColor.secondaryFixedDim,
      onSecondary: MyColor.onSecondaryFixed,
      secondaryContainer: Color(0xFF2A2416),
      onSecondaryContainer: MyColor.secondaryFixed,
      tertiary: MyColor.emeraldLight,
      onTertiary: MyColor.onSecondaryFixed,
      tertiaryContainer: MyColor.emeraldDark,
      onTertiaryContainer: Color(0xFFD6F4EE),
      error: MyColor.darkError,
      onError: MyColor.onSecondaryFixed,
      errorContainer: MyColor.darkErrorContainer,
      onErrorContainer: MyColor.darkOnErrorContainer,
      surface: MyColor.darkSurface,
      onSurface: MyColor.darkOnSurface,
      surfaceContainerLowest: MyColor.darkSurfaceContainerLowest,
      surfaceContainerLow: MyColor.darkSurfaceContainerLow,
      surfaceContainer: MyColor.darkSurfaceContainer,
      surfaceContainerHigh: MyColor.darkSurfaceContainerHigh,
      surfaceContainerHighest: MyColor.darkSurfaceContainerHighest,
      onSurfaceVariant: MyColor.darkOnSurfaceVariant,
      outline: MyColor.darkOutline,
      outlineVariant: MyColor.darkOutlineVariant,
      shadow: MyColor.black,
      scrim: MyColor.black,
      inverseSurface: MyColor.surfaceBright,
      onInverseSurface: MyColor.onSurface,
      inversePrimary: MyColor.onPrimaryFixed,
      surfaceTint: Colors.transparent,
    ),
  );

  static ThemeData _buildTheme(
    BuildContext context, {
    required bool isDark,
    required ColorScheme colorScheme,
  }) {
    final scaffoldBg = isDark ? MyColor.darkSurface : MyColor.surface;
    final cardColor = isDark
        ? MyColor.darkSurfaceContainerHigh
        : MyColor.surfaceContainerLowest;
    final navSurface = isDark
        ? MyColor.darkSurfaceMid
        : MyColor.surfaceContainerLowest;
    final textSecondary = isDark
        ? MyColor.darkOnSurfaceVariant
        : MyColor.onSurfaceVariant;
    final textTertiary = isDark ? const Color(0xFF8E918F) : MyColor.gray400;
    final tm = tabletSizeMultiplier(context);
    final sp = responsiveSpacing(context);
    final textTheme = _buildTextTheme(context, isDark: isDark);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      platform: TargetPlatform.iOS,
      visualDensity: visualDensity,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: scaffoldBg,
      canvasColor: scaffoldBg,
      cardColor: cardColor,
      dividerColor: colorScheme.outlineVariant,
      shadowColor: colorScheme.shadow,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: colorScheme.primary.withValues(alpha: 0.04),
      focusColor: colorScheme.secondary.withValues(alpha: 0.12),
      colorScheme: colorScheme,
      textTheme: textTheme,
      cupertinoOverrideTheme: cupertino.CupertinoThemeData(
        brightness: colorScheme.brightness,
        primaryColor: colorScheme.primary,
        primaryContrastingColor: colorScheme.onPrimary,
        scaffoldBackgroundColor: scaffoldBg,
        barBackgroundColor: cardColor.withValues(alpha: 0.92),
        textTheme: cupertino.CupertinoTextThemeData(
          primaryColor: colorScheme.primary,
          textStyle: textTheme.bodyMedium,
          actionTextStyle: textTheme.labelLarge?.copyWith(
            color: colorScheme.primary,
          ),
          navTitleTextStyle: textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
      iconTheme: IconThemeData(
        color: colorScheme.onSurfaceVariant,
        size: getResponsiveSize(context, 20.w, 16.w, 24.w),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurfaceVariant,
          backgroundColor: colorScheme.primary.withValues(
            alpha: isDark ? 0.16 : 0.055,
          ),
          shape: const CircleBorder(),
          highlightColor: Colors.transparent,
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: isTablet(context),
        titleSpacing: getResponsiveSize(context, 16.w, 12.w, 24.w),
        backgroundColor: isDark
            ? MyColor.darkSurfaceMid
            : MyColor.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        iconTheme: IconThemeData(
          color: colorScheme.onSurfaceVariant,
          size: getResponsiveSize(context, 20.w, 16.w, 24.w),
        ),
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: getResponsiveTextSize(context, 16.sp, 15.sp, 18.sp),
          fontFamily: MyString.poppinsMedium,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
        ),
        toolbarHeight: getResponsiveSize(context, 56.h, 75.h, 64.h),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 1.0,
        margin: EdgeInsets.zero,
        color: cardColor,
        shadowColor: colorScheme.primary.withValues(
          alpha: isDark ? 0.18 : 0.12,
        ),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18.r * tm)),
          side: BorderSide(
            color: colorScheme.outline.withValues(alpha: isDark ? 0.34 : 0.30),
            width: 0.75,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.primary,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
      ),
      inputDecorationTheme: _buildInputDecoration(
        context,
        isDark: isDark,
        colorScheme: colorScheme,
        hintColor: textTertiary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
          elevation: 0,
          padding: EdgeInsets.symmetric(
            horizontal: 20.w * sp,
            vertical: 14.h * sp,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r * tm),
          ),
        ),
      ),
      elevatedButtonTheme: _buildElevatedButton(
        context,
        isDark: isDark,
        colorScheme: colorScheme,
      ),
      outlinedButtonTheme: _buildOutlinedButton(
        context,
        isDark: isDark,
        colorScheme: colorScheme,
      ),
      textButtonTheme: _buildTextButton(context, colorScheme: colorScheme),
      chipTheme: _buildChipTheme(
        context,
        isDark: isDark,
        colorScheme: colorScheme,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline.withValues(alpha: 0.20),
        thickness: 0.8 * tm,
        space: 1.0.h * sp,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.secondary,
        linearTrackColor: colorScheme.secondary.withValues(alpha: 0.15),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navSurface,
        selectedItemColor: isDark
            ? MyColor.secondaryFixedDim
            : colorScheme.primary,
        unselectedItemColor: textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r * tm),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isDark ? MyColor.secondaryFixedDim : colorScheme.primary,
            );
          }
          return IconThemeData(color: textTertiary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: isDark ? MyColor.secondaryFixedDim : colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            );
          }
          return TextStyle(color: textTertiary, fontSize: 12);
        }),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.dragged)) {
            return colorScheme.primary.withValues(alpha: 0.88);
          }
          if (states.contains(WidgetState.hovered)) {
            return colorScheme.primary.withValues(alpha: 0.72);
          }
          return colorScheme.primary.withValues(alpha: 0.45);
        }),
        trackColor: WidgetStatePropertyAll(
          colorScheme.primary.withValues(alpha: 0.08),
        ),
        radius: const Radius.circular(999),
        thickness: const WidgetStatePropertyAll(3),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r * tm),
        ),
        backgroundColor: isDark ? MyColor.darkSurfaceContainerHigh : MyColor.onSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? MyColor.darkOnSurface : MyColor.white,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shadowColor: colorScheme.primary.withValues(alpha: 0.20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r * tm),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.28)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shadowColor: colorScheme.primary.withValues(alpha: 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r * tm)),
        ),
        dragHandleColor: colorScheme.outline.withValues(alpha: 0.4),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.28);
        }),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(
          color: colorScheme.outline.withValues(alpha: 0.65),
          width: 1.4,
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colorScheme.primary
              : Colors.transparent;
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? MyColor.darkSurfaceContainer : MyColor.onSurface,
          borderRadius: BorderRadius.circular(8.r),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: isDark ? MyColor.darkOnSurface : MyColor.white,
        ),
      ),
      extensions: [isDark ? AppThemeColors.dark() : AppThemeColors.light()],
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  SHARED BUILDERS
  // ═══════════════════════════════════════════════════════════

  static TextTheme _buildTextTheme(
    BuildContext context, {
    required bool isDark,
  }) {
    final Color high = isDark ? MyColor.darkOnSurface : MyColor.onSurface;
    final Color mid = isDark
        ? MyColor.darkOnSurfaceVariant
        : MyColor.onSurfaceVariant;
    final Color muted = isDark ? MyColor.darkOutline : MyColor.gray400;
    final double ts = responsiveTextScale(context);

    return TextTheme(
      displayLarge: TextStyle(
        color: high,
        fontFamily: MyString.poppinsMedium,
        fontSize: getResponsiveTextSize(context, 32.sp, 30.sp, 40.sp) * ts,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      displayMedium: TextStyle(
        color: high,
        fontFamily: MyString.poppinsMedium,
        fontSize: getResponsiveTextSize(context, 28.sp, 26.sp, 36.sp) * ts,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      displaySmall: TextStyle(
        color: high,
        fontFamily: MyString.poppinsMedium,
        fontSize: getResponsiveTextSize(context, 24.sp, 22.sp, 32.sp) * ts,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(
        color: high,
        fontFamily: MyString.poppinsMedium,
        fontSize: getResponsiveTextSize(context, 20.sp, 19.sp, 24.sp) * ts,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      titleMedium: TextStyle(
        color: high,
        fontFamily: MyString.poppinsMedium,
        fontSize: getResponsiveTextSize(context, 16.sp, 15.sp, 18.sp) * ts,
        fontWeight: FontWeight.w500,
      ),
      titleSmall: TextStyle(
        color: mid,
        fontFamily: MyString.poppinsRegular,
        fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
        fontWeight: FontWeight.w400,
      ),
      bodyLarge: TextStyle(
        color: high,
        fontFamily: MyString.rubikRegular,
        fontSize: getResponsiveTextSize(context, 16.sp, 15.sp, 18.sp) * ts,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        color: high,
        fontFamily: MyString.rubikRegular,
        fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodySmall: TextStyle(
        color: mid,
        fontFamily: MyString.rubikRegular,
        fontSize: getResponsiveTextSize(context, 10.sp, 9.5.sp, 12.sp) * ts,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: TextStyle(
        color: mid,
        fontFamily: MyString.poppinsMedium,
        fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        color: mid,
        fontFamily: MyString.poppinsRegular,
        fontSize: getResponsiveTextSize(context, 12.sp, 11.sp, 14.sp) * ts,
        fontWeight: FontWeight.w400,
      ),
      labelSmall: TextStyle(
        color: muted,
        fontFamily: MyString.poppinsRegular,
        fontSize: getResponsiveTextSize(context, 10.sp, 9.5.sp, 12.sp) * ts,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
      ),
    );
  }

  static InputDecorationTheme _buildInputDecoration(
    BuildContext context, {
    required bool isDark,
    required ColorScheme colorScheme,
    required Color hintColor,
  }) {
    final double ts = responsiveTextScale(context);
    final double sp = responsiveSpacing(context);
    final double tm = tabletSizeMultiplier(context);
    final Color fillColor = isDark
        ? MyColor.darkSurfaceMid.withValues(alpha: 0.72)
        : MyColor.surfaceContainerLowest;
    final Color borderColor = isDark
        ? MyColor.darkOutlineVariant
        : MyColor.outlineVariant;
    final Color errColor = colorScheme.error;

    return InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: fillColor,
      prefixIconColor: colorScheme.primary,
      labelStyle: TextStyle(
        fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
        color: colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w400,
      ),
      hintStyle: TextStyle(
        fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
        color: hintColor,
        letterSpacing: 0.3,
        fontWeight: FontWeight.w400,
      ),
      contentPadding: EdgeInsets.symmetric(
        vertical: 12.h * sp,
        horizontal: 16.w * sp,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14.r * tm)),
        borderSide: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.75),
          width: 1.4 * tm,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14.r * tm)),
        borderSide: BorderSide(color: borderColor, width: 0.9 * tm),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14.r * tm)),
        borderSide: BorderSide(
          color: errColor.withValues(alpha: 0.65),
          width: 1.2 * tm,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14.r * tm)),
        borderSide: BorderSide(color: errColor, width: 1.5 * tm),
      ),
    );
  }

  static ElevatedButtonThemeData _buildElevatedButton(
    BuildContext context, {
    required bool isDark,
    required ColorScheme colorScheme,
  }) {
    final double ts = responsiveTextScale(context);
    final double sp = responsiveSpacing(context);
    final double tm = tabletSizeMultiplier(context);
    return ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.surfaceContainerHighest;
          }
          if (states.contains(WidgetState.pressed)) {
            return isDark ? MyColor.onPrimaryFixed : MyColor.onPrimaryFixedVariant;
          }
          return colorScheme.primary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurfaceVariant;
          }
          return colorScheme.onPrimary;
        }),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r * tm),
          ),
        ),
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(vertical: 15.h * sp, horizontal: 22.w * sp),
        ),
        textStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: getResponsiveTextSize(context, 15.sp, 14.sp, 17.sp) * ts,
            fontFamily: MyString.poppinsMedium,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        elevation: const WidgetStatePropertyAll(0),
        minimumSize: WidgetStateProperty.all(
          Size(
            getResponsiveSize(context, 100.w, 85.w, 120.w),
            getResponsiveSize(context, 48.h, 42.h, 54.h),
          ),
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButton(
    BuildContext context, {
    required bool isDark,
    required ColorScheme colorScheme,
  }) {
    final double ts = responsiveTextScale(context);
    final double sp = responsiveSpacing(context);
    final double tm = tabletSizeMultiplier(context);
    final Color col = isDark ? colorScheme.secondary : colorScheme.primary;

    return OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(col),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused) ||
              states.contains(WidgetState.pressed)) {
            return BorderSide(color: col, width: 1.5 * tm);
          }
          return BorderSide(color: col.withValues(alpha: 0.36), width: 1.0 * tm);
        }),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r * tm),
          ),
        ),
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(vertical: 14.h * sp, horizontal: 20.w * sp),
        ),
        textStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
            fontFamily: MyString.poppinsMedium,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        minimumSize: WidgetStateProperty.all(
          Size(
            getResponsiveSize(context, 100.w, 85.w, 120.w),
            getResponsiveSize(context, 46.h, 42.h, 52.h),
          ),
        ),
      ),
    );
  }

  static TextButtonThemeData _buildTextButton(
    BuildContext context, {
    required ColorScheme colorScheme,
  }) {
    final double ts = responsiveTextScale(context);
    final double sp = responsiveSpacing(context);
    return TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(colorScheme.primary),
        overlayColor: WidgetStateProperty.all(
          colorScheme.primary.withValues(alpha: 0.06),
        ),
        textStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: getResponsiveTextSize(context, 14.sp, 13.sp, 16.sp) * ts,
            fontFamily: MyString.poppinsMedium,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(vertical: 8.h * sp, horizontal: 16.w * sp),
        ),
      ),
    );
  }

  static ChipThemeData _buildChipTheme(
    BuildContext context, {
    required bool isDark,
    required ColorScheme colorScheme,
  }) {
    return ChipThemeData(
      backgroundColor: colorScheme.primary.withValues(alpha: 0.06),
      selectedColor: colorScheme.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontSize: 12.sp,
        color: colorScheme.onSurface,
        fontFamily: MyString.poppinsRegular,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: TextStyle(
        fontSize: 12.sp,
        color: colorScheme.primary,
        fontFamily: MyString.poppinsRegular,
        fontWeight: FontWeight.w600,
      ),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: colorScheme.outline.withValues(alpha: isDark ? 0.30 : 0.22),
          width: 0.8,
        ),
      ),
      elevation: 0,
      pressElevation: 0,
    );
  }
}
