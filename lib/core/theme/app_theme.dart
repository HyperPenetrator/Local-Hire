import 'package:flutter/material.dart';

import 'app_tokens.dart';

class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.red,
      onPrimary: AppColors.paper,
      primaryContainer: AppColors.red.withValues(alpha: 0.1),
      onPrimaryContainer: AppColors.redDark,
      secondary: AppColors.river,
      onSecondary: AppColors.paper,
      secondaryContainer: AppColors.riverTint,
      onSecondaryContainer: AppColors.river,
      tertiary: AppColors.gold,
      onTertiary: AppColors.paper,
      tertiaryContainer: AppColors.riverTint,
      onTertiaryContainer: AppColors.river,
      error: AppColors.redDark,
      onError: AppColors.paper,
      errorContainer: AppColors.amber,
      onErrorContainer: AppColors.amberText,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
      shadow: Colors.transparent,
      scrim: Colors.transparent,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.paper,
      inversePrimary: AppColors.red,
      surfaceTint: Colors.transparent,
    );

    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: AppFonts.display,
        fontFamilyFallback: [AppFonts.bengali, AppFonts.devanagari],
        fontSize: AppTextSizes.display_lg,
        fontWeight: FontWeight.w700,
        color: AppColors.red,
        height: AppLineHeights.display_lg,
      ),
      displayMedium: TextStyle(
        fontFamily: AppFonts.headline,
        fontFamilyFallback: [AppFonts.bengali, AppFonts.devanagari],
        fontSize: AppTextSizes.headline_lg,
        fontWeight: FontWeight.w700,
        color: AppColors.redDark,
        height: AppLineHeights.headline_lg,
      ),
      displaySmall: TextStyle(
        fontFamily: AppFonts.headline,
        fontFamilyFallback: [AppFonts.bengali, AppFonts.devanagari],
        fontSize: AppTextSizes.headline_md,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: AppLineHeights.headline_mg,
      ),
      headlineLarge: TextStyle(
        fontFamily: AppFonts.title,
        fontFamilyFallback: [AppFonts.bengali, AppFonts.devanagari],
        fontSize: AppTextSizes.artistNameDetail,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      headlineMedium: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.cardTitle,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      headlineSmall: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.cardTitle,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      titleLarge: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.body,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      titleMedium: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.body,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      titleSmall: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.bodySmall,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      bodyLarge: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.body,
        fontWeight: FontWeight.w400,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.bodySmall,
        fontWeight: FontWeight.w400,
        color: AppColors.ink,
        height: AppLineHeights.body,
      ),
      bodySmall: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.meta,
        fontWeight: FontWeight.w400,
        color: AppColors.muted,
        height: AppLineHeights.body,
      ),
      labelLarge: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.button,
        fontWeight: FontWeight.w600,
        color: AppColors.paper,
        height: 1.0,
      ),
      labelMedium: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.chip,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
        height: 1.0,
      ),
      labelSmall: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: AppTextSizes.bottomTabLabel,
        fontWeight: FontWeight.w500,
        color: AppColors.muted,
        height: 1.0,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bone,
      fontFamily: AppFonts.body,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevations.none,
        scrolledUnderElevation: AppElevations.none,
        centerTitle: false,
        titleTextStyle: textTheme.displayLarge!.copyWith(
          fontSize: AppTextSizes.wordmark,
        ),
        toolbarHeight: 56,
        shape: const Border(
          bottom: BorderSide(color: AppColors.line, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevations.none,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: AppBorders.line,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenSide,
          vertical: AppSpacing.cardGap / 2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: AppColors.paper,
          disabledBackgroundColor: AppColors.red.withValues(alpha: 0.4),
          disabledForegroundColor: AppColors.paper.withValues(alpha: 0.6),
          minimumSize: Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.primaryButton),
          elevation: AppElevations.none,
          shadowColor: Colors.transparent,
          side: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: AppColors.paper,
          disabledBackgroundColor: AppColors.red.withValues(alpha: 0.4),
          disabledForegroundColor: AppColors.paper.withValues(alpha: 0.6),
          minimumSize: Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.primaryButton),
          elevation: AppElevations.none,
          shadowColor: Colors.transparent,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.river,
          disabledForegroundColor: AppColors.river.withValues(alpha: 0.4),
          minimumSize: Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: textTheme.labelLarge!.copyWith(
            color: AppColors.river,
            fontWeight: FontWeight.w600,
          ),
          side: AppBorders.river,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
          elevation: AppElevations.none,
          shadowColor: Colors.transparent,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.muted,
          disabledForegroundColor: AppColors.muted.withValues(alpha: 0.4),
          minimumSize: Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: textTheme.labelMedium!.copyWith(
            color: AppColors.muted,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        labelStyle: textTheme.bodyMedium!.copyWith(color: AppColors.muted),
        hintStyle: textTheme.bodyMedium!.copyWith(color: AppColors.muted),
        floatingLabelStyle: textTheme.bodySmall!.copyWith(color: AppColors.river),
        errorStyle: textTheme.bodySmall!.copyWith(color: AppColors.redDark),
        border: OutlineInputBorder(
          borderRadius: AppRadii.formField,
          borderSide: AppBorders.line,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.formField,
          borderSide: AppBorders.line,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.formField,
          borderSide: AppBorders.river,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.formField,
          borderSide: BorderSide(color: AppColors.redDark, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.formField,
          borderSide: BorderSide(color: AppColors.redDark, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.paper,
        disabledColor: AppColors.paper.withValues(alpha: 0.5),
        selectedColor: AppColors.river,
        secondarySelectedColor: AppColors.riverTint,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        labelStyle: textTheme.labelMedium!.copyWith(color: AppColors.ink),
        secondaryLabelStyle: textTheme.labelMedium!.copyWith(color: AppColors.paper),
        side: AppBorders.line,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.chip),
        elevation: AppElevations.none,
        shadowColor: Colors.transparent,
        pressElevation: AppElevations.none,
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.red,
        unselectedLabelColor: AppColors.muted,
        labelStyle: textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: AppTextSizes.bottomTabLabel,
        ),
        unselectedLabelStyle: textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: AppTextSizes.bottomTabLabel,
        ),
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.red, width: 2.5),
          insets: EdgeInsets.zero,
        ),
        dividerColor: AppColors.line,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.red.withValues(alpha: 0.1);
          }
          return Colors.transparent;
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.paper,
        selectedItemColor: AppColors.red,
        unselectedItemColor: AppColors.muted,
        selectedLabelStyle: textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: AppTextSizes.bottomTabLabel,
        ),
        unselectedLabelStyle: textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w400,
          fontSize: AppTextSizes.bottomTabLabel,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: AppElevations.none,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.paper,
        indicatorColor: AppColors.red.withValues(alpha: 0.1),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelSmall!.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: AppTextSizes.bottomTabLabel,
              color: AppColors.red,
            );
          }
          return textTheme.labelSmall!.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: AppTextSizes.bottomTabLabel,
            color: AppColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: AppColors.red, size: 17);
          }
          return IconThemeData(color: AppColors.muted, size: 17);
        }),
        height: 56,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevations.none,
        shadowColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevations.none,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.infoBox,
          side: AppBorders.line,
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: textTheme.bodySmall!.copyWith(
          color: AppColors.paper,
          fontSize: AppTextSizes.toast,
        ),
        actionTextColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.toast),
        elevation: AppElevations.none,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.red,
        linearTrackColor: AppColors.line,
        circularTrackColor: AppColors.line,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.red;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.paper),
        side: AppBorders.line,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.red;
          return AppColors.line;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.red;
          return AppColors.paper;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.red.withValues(alpha: 0.3);
          return AppColors.line;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.red,
        inactiveTrackColor: AppColors.line,
        thumbColor: AppColors.red,
        overlayColor: AppColors.red.withValues(alpha: 0.1),
        valueIndicatorColor: AppColors.red,
        valueIndicatorTextStyle: textTheme.labelSmall!.copyWith(color: AppColors.paper),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.red,
        foregroundColor: AppColors.paper,
        elevation: AppElevations.none,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minVerticalPadding: 8,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium,
        leadingAndTrailingTextStyle: textTheme.bodyMedium,
        iconColor: AppColors.muted,
        textColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ),
    );
  }
}