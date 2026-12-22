import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'tokens.dart';

/// Temi chiaro e scuro: font di sistema, pochi bordi, pulsanti a pillola, ombre solo sulla carta.
class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentContainer,
      onPrimaryContainer: c.onAccentContainer,
      secondary: c.ink,
      onSecondary: c.surface,
      secondaryContainer: c.accentContainer,
      onSecondaryContainer: c.onAccentContainer,
      error: c.danger,
      onError: b == Brightness.light ? Colors.white : const Color(0xFF2A0B08),
      errorContainer: c.dangerContainer,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.secondary,
      outline: c.control,
      outlineVariant: c.line,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.paper,
      surfaceContainer: c.paper,
      surfaceContainerHigh: c.paper,
      surfaceContainerHighest: c.sunken,
      tertiary: c.success,
      onTertiary: b == Brightness.light ? Colors.white : const Color(0xFF06231A),
      tertiaryContainer: c.successContainer,
      onTertiaryContainer: c.success,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: b,
      scaffoldBackgroundColor: c.paper,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );

    final t = base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink);
    const pill = StadiumBorder();
    const buttonText = TextStyle(fontWeight: FontWeight.w600, fontSize: 15, letterSpacing: 0.1);

    return base.copyWith(
      textTheme: t.copyWith(
        displaySmall: t.displaySmall?.copyWith(fontSize: 32, height: 38 / 32, fontWeight: FontWeight.w700, letterSpacing: -0.6),
        headlineSmall: t.headlineSmall?.copyWith(fontSize: 24, height: 30 / 24, fontWeight: FontWeight.w700, letterSpacing: -0.3),
        titleLarge: t.titleLarge?.copyWith(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700, letterSpacing: -0.3),
        titleMedium: t.titleMedium?.copyWith(fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w600),
        titleSmall: t.titleSmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        bodyLarge: t.bodyLarge?.copyWith(fontSize: 16, height: 24 / 16),
        bodyMedium: t.bodyMedium?.copyWith(fontSize: 14, height: 20 / 14),
        bodySmall: t.bodySmall?.copyWith(fontSize: 12, height: 16 / 12, color: c.secondary),
        // Intestazioni delle sezioni ("Aspetto", "Sicurezza"…): piccole, sopra il gruppo.
        labelLarge: t.labelLarge?.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w600, letterSpacing: 0.2),
        labelMedium: t.labelMedium?.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.paper,
        foregroundColor: c.ink,
        elevation: 0,
        // Quando il contenuto scorre sotto, una linea sottile separa la barra dal testo.
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: c.line,
        centerTitle: false,
        toolbarHeight: 60,
        // Dimensione esplicita: nel tema base i TextStyle non hanno ancora le misure.
        titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.ink, letterSpacing: -0.4),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: Radii.mdAll, side: BorderSide(color: c.line)),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentContainer,
        elevation: 0,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? c.ink : c.secondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.onAccentContainer : c.secondary),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentContainer,
        selectedIconTheme: IconThemeData(color: c.onAccentContainer),
        unselectedIconTheme: IconThemeData(color: c.secondary),
        selectedLabelTextStyle: TextStyle(fontSize: 12.5, color: c.ink, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: TextStyle(fontSize: 12.5, color: c.secondary, fontWeight: FontWeight.w500),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentContainer,
        elevation: 0,
        tileHeight: 52,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 15,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? c.onAccentContainer : c.ink,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.onAccentContainer : c.secondary),
        ),
      ),
      // La barra laterale del computer è fissa a lato della finestra: angoli dritti, senza ombra.
      drawerTheme: DrawerThemeData(backgroundColor: c.surface, elevation: 0, shape: const RoundedRectangleBorder()),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: c.ink,
          side: BorderSide(color: c.control),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: c.accent,
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accentContainer,
        foregroundColor: c.onAccentContainer,
        elevation: 0,
        shape: pill,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(borderRadius: Radii.smAll, borderSide: BorderSide(color: c.control)),
        enabledBorder: OutlineInputBorder(borderRadius: Radii.smAll, borderSide: BorderSide(color: c.control)),
        // Campo spento (es. riga esclusa in "Campi trovati"): più leggero di quello attivo.
        disabledBorder: OutlineInputBorder(borderRadius: Radii.smAll, borderSide: BorderSide(color: c.line)),
        focusedBorder: OutlineInputBorder(borderRadius: Radii.smAll, borderSide: BorderSide(color: c.accent, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: Radii.smAll, borderSide: BorderSide(color: c.danger)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: Radii.smAll, borderSide: BorderSide(color: c.danger, width: 2)),
        labelStyle: TextStyle(color: c.secondary),
        helperStyle: TextStyle(color: c.secondary, fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.secondary,
        minVerticalPadding: 12,
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        subtitleTextStyle: TextStyle(fontSize: 13.5, height: 18 / 13.5, color: c.secondary),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: c.control),
        backgroundColor: c.surface,
        selectedColor: c.accentContainer,
        checkmarkColor: c.onAccentContainer,
        labelStyle: TextStyle(fontSize: 14, color: c.ink),
        secondaryLabelStyle: TextStyle(fontSize: 14, color: c.onAccentContainer, fontWeight: FontWeight.w600),
        shape: pill,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(color: c.paper, fontSize: 14),
        actionTextColor: b == Brightness.light ? AppColors.dark.accent : AppColors.light.accent,
        shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: Radii.lgAll),
        titleTextStyle: TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700, color: c.ink, letterSpacing: -0.3),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: c.control,
        // Su tablet e computer il foglio non si allarga a tutto lo schermo.
        constraints: const BoxConstraints(maxWidth: 640),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg))),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        elevation: 3,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: Radii.smAll, side: BorderSide(color: c.line)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.ink, borderRadius: Radii.smAll),
        textStyle: TextStyle(color: c.paper, fontSize: 12.5),
      ),
      sliderTheme: base.sliderTheme.copyWith(activeTrackColor: c.accent, thumbColor: c.accent, inactiveTrackColor: c.accentContainer),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent, linearTrackColor: c.accentContainer),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onAccent : c.control,
        ),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.surface),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accent : c.control,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        side: BorderSide(color: c.control, width: 1.5),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: c.control),
          foregroundColor: c.ink,
          selectedBackgroundColor: c.accentContainer,
          selectedForegroundColor: c.onAccentContainer,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
