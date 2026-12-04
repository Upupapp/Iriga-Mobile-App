import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/iriga_art.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Central ThemeData for the Iriga Mobile app. Every screen should pull
/// colors/type/radii from here (or the token files it composes) rather than
/// hard-coding values — see IRIGA_MOBILE_WEB_ALIGNMENT.md Section 1.
///
/// The 2026-12 design (docs/DESIGN_GUIDELINES.md §0, "Modern SaaS"): flat
/// white surfaces with 1px slate hairlines on a quiet canvas, rounded 12
/// controls, brand-blue focus rings, Ribbon Yellow for the one main action,
/// navy for structure. No glass, no clay, no gradients outside the brand
/// moments (splash, onboarding, sign-in).
class AppTheme {
  AppTheme._();

  static const _fieldRadius = BorderRadius.all(Radius.circular(AppRadius.md));

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.sans,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy700,
        primary: AppColors.navy700,
        secondary: AppColors.gold500,
        error: AppColors.danger,
        surface: AppColors.surface,
        brightness: Brightness.light,
      ),
    );

    final transitions = {
      for (final e in base.pageTransitionsTheme.builders.entries) e.key: BackdropPageTransitionsBuilder(e.value),
    };

    return base.copyWith(
      // Clear: each page paints the soft backdrop beneath itself (see
      // [BackdropPageTransitionsBuilder]), so cards above it are glass.
      scaffoldBackgroundColor: AppColors.clear,
      pageTransitionsTheme: PageTransitionsTheme(builders: transitions),
      textTheme: base.textTheme.copyWith(
        headlineMedium: AppTypography.h1,
        headlineSmall: AppTypography.h2,
        titleMedium: AppTypography.h3,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.button,
      ),
      appBarTheme: AppBarTheme(
        // Clear: the bar takes the page's own backdrop.
        backgroundColor: AppColors.clear,
        // A clear bar can't infer its status-bar icons from its colour: dark
        // icons, for the light pages every app bar sits on.
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        foregroundColor: AppColors.navy900,
        iconTheme: const IconThemeData(color: AppColors.navy800),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: AppColors.clear,
        titleTextStyle: AppTypography.h3.copyWith(fontWeight: FontWeight.w700, color: AppColors.navy900),
      ),
      // Sheets and dialogs: near-opaque frosted white, generous radius, a
      // handle on sheets. Readability first: barely translucent.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.clear,
        showDragHandle: false,
        dragHandleColor: AppColors.slate300,
        modalBarrierColor: AppColors.navy950.withValues(alpha: 0.45),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.clear,
        barrierColor: AppColors.navy950.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        titleTextStyle: AppTypography.h3.copyWith(fontWeight: FontWeight.w700, color: AppColors.navy900),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: AppColors.clear,
        elevation: 6,
        shadowColor: AppColors.navy900.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.slate200),
        ),
        textStyle: const TextStyle(fontSize: AppTextSize.body, color: AppColors.navy900),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.surface.withValues(alpha: 0.98)),
          surfaceTintColor: const WidgetStatePropertyAll(AppColors.clear),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg))),
        ),
      ),
      // Chips: white with a slate edge; selected is navy with white text,
      // the "filter pill" of SaaS toolbars.
      chipTheme: const ChipThemeData(
        shape: StadiumBorder(),
        side: BorderSide(color: AppColors.slate200),
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.brand50,
        checkmarkColor: AppColors.brand700,
        labelStyle: TextStyle(fontSize: AppTextSize.helper, fontWeight: FontWeight.w600, color: AppColors.navy800),
        secondaryLabelStyle: TextStyle(fontSize: AppTextSize.helper, fontWeight: FontWeight.w600, color: AppColors.brand700),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.slate200),
        ),
        margin: EdgeInsets.zero,
      ),
      // Fields: flat white with a slate edge, brand blue while focused and
      // red in error — the SaaS form field. 16 vertical padding: some residents are older adults who need
      // clearly separated, easy-to-target fields.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        prefixIconColor: AppColors.slate500,
        suffixIconColor: AppColors.slate500,
        // A slate hairline at rest (it was white, and on the light page a
        // field could go unnoticed): identifiable at a glance.
        border: const OutlineInputBorder(borderRadius: _fieldRadius, borderSide: BorderSide(color: AppColors.slate300)),
        enabledBorder: const OutlineInputBorder(borderRadius: _fieldRadius, borderSide: BorderSide(color: AppColors.slate300)),
        focusedBorder: const OutlineInputBorder(borderRadius: _fieldRadius, borderSide: BorderSide(color: AppColors.brand500, width: 1.6)),
        errorBorder: const OutlineInputBorder(borderRadius: _fieldRadius, borderSide: BorderSide(color: AppColors.rose500, width: 1.4)),
        focusedErrorBorder: const OutlineInputBorder(borderRadius: _fieldRadius, borderSide: BorderSide(color: AppColors.rose600, width: 1.8)),
        disabledBorder: const OutlineInputBorder(borderRadius: _fieldRadius, borderSide: BorderSide(color: AppColors.slate200)),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        labelStyle: const TextStyle(color: AppColors.navy700, fontSize: AppTextSize.body, fontWeight: FontWeight.w500),
        floatingLabelStyle: const TextStyle(color: AppColors.navy800, fontWeight: FontWeight.w600),
        errorStyle: const TextStyle(color: AppColors.rose700, fontSize: AppTextSize.label, fontWeight: FontWeight.w500),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold400,
          foregroundColor: AppColors.navy950,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: AppTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy900,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.slate300),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: AppTypography.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brand700,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: AppTypography.button,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: AppColors.navy800)),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        elevation: 3,
        highlightElevation: 1,
      ),
      // Brand blue means "on" (the SaaS toggle): white thumb on a blue track.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => AppColors.surface),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.brand500 : AppColors.slate300),
        trackOutlineColor: const WidgetStatePropertyAll(AppColors.clear),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.brand500 : AppColors.surface),
        checkColor: const WidgetStatePropertyAll(AppColors.surface),
        side: const BorderSide(color: AppColors.slate400, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm - 2)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.brand500 : AppColors.slate400),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.brand500,
        linearTrackColor: AppColors.slate200,
        circularTrackColor: AppColors.slate200,
      ),
      sliderTheme: const SliderThemeData(activeTrackColor: AppColors.brand500, thumbColor: AppColors.brand500, inactiveTrackColor: AppColors.slate200),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.navy900,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.navy900,
        dividerColor: AppColors.slate200,
        indicatorSize: TabBarIndicatorSize.label,
      ),
      listTileTheme: const ListTileThemeData(iconColor: AppColors.navy700, textColor: AppColors.navy900),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.clear,
        headerBackgroundColor: AppColors.navy900,
        headerForegroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        todayBorder: const BorderSide(color: AppColors.brand500, width: 1.5),
        todayForegroundColor: const WidgetStatePropertyAll(AppColors.navy900),
        dayBackgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.brand500 : null),
        dayForegroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.surface : null),
        yearBackgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.brand500 : null),
        yearForegroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.surface : null),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: AppColors.navy800),
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: AppColors.slate600),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
        dialHandColor: AppColors.brand500,
        hourMinuteColor: AppColors.slate100,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.slate200, thickness: 1, space: 1),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.navy900,
        unselectedItemColor: AppColors.slate500,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy950,
        contentTextStyle: const TextStyle(color: AppColors.surface, fontFamily: AppTypography.sans),
        actionTextColor: AppColors.gold300,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        elevation: 4,
      ),
    );
  }
}
