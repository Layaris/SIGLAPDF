import 'package:flutter/material.dart';

/// Palette "inchiostro su carta calda": sfondo color carta leggermente caldo, così la pagina bianca del
/// PDF risalta come un oggetto; testo blu-inchiostro scuro; un solo accento, lo stesso blu della firma.
class AppColors {
  const AppColors._({
    required this.paper,
    required this.surface,
    required this.sunken,
    required this.ink,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.secondary,
    required this.line,
    required this.control,
    required this.success,
    required this.successContainer,
    required this.danger,
    required this.dangerContainer,
  });

  /// Sfondo delle schermate.
  final Color paper;

  /// Schede, barre, fogli e dialoghi.
  final Color surface;

  /// Piano "incassato" su cui stanno le pagine nell'editor e nelle miniature.
  final Color sunken;
  final Color ink;
  final Color accent;
  final Color onAccent;

  /// Sfondo tenue dell'accento (pulsanti secondari, voce scelta, indicatore della navigazione).
  final Color accentContainer;
  final Color onAccentContainer;
  final Color secondary;

  /// Divisori e bordi delle schede.
  final Color line;

  /// Bordo di campi, interruttori e pulsanti delineati: contrasto almeno 3:1 sulla superficie.
  final Color control;
  final Color success;
  final Color successContainer;
  final Color danger;
  final Color dangerContainer;

  static const light = AppColors._(
    paper: Color(0xFFF4F2ED),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFE9E6DE),
    ink: Color(0xFF17233D),
    accent: Color(0xFF2443C9),
    onAccent: Color(0xFFFFFFFF),
    accentContainer: Color(0xFFE3E8FB),
    onAccentContainer: Color(0xFF15297F),
    secondary: Color(0xFF5B6170),
    line: Color(0xFFE4E0D7),
    control: Color(0xFF878C96),
    success: Color(0xFF157347),
    successContainer: Color(0xFFE2F1E9),
    danger: Color(0xFFB42318),
    dangerContainer: Color(0xFFFBE9E7),
  );

  static const dark = AppColors._(
    paper: Color(0xFF111318),
    surface: Color(0xFF1A1D24),
    sunken: Color(0xFF0B0D11),
    ink: Color(0xFFECE9E2),
    accent: Color(0xFF9DB0FF),
    onAccent: Color(0xFF0B1438),
    accentContainer: Color(0xFF273152),
    onAccentContainer: Color(0xFFDCE3FF),
    secondary: Color(0xFFA4AAB6),
    line: Color(0xFF2B303B),
    control: Color(0xFF717A8C),
    success: Color(0xFF5BCB95),
    successContainer: Color(0xFF16302A),
    danger: Color(0xFFFF8A80),
    dangerContainer: Color(0xFF3A1A1A),
  );

  /// Colori di ciò che si disegna SOPRA la pagina bianca del PDF (selezione, maniglie): sempre quelli
  /// chiari, anche nel tema scuro, altrimenti su fondo bianco non si vedrebbero.
  static const page = light;

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Ombra "da foglio" solo per gli oggetti di carta: pagine, miniature, anteprime delle firme.
List<BoxShadow> paperShadow(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return [
    BoxShadow(color: (dark ? Colors.black : AppColors.light.ink).withValues(alpha: dark ? 0.40 : 0.06), offset: const Offset(0, 1), blurRadius: 2),
    BoxShadow(color: (dark ? Colors.black : AppColors.light.ink).withValues(alpha: dark ? 0.30 : 0.08), offset: const Offset(0, 6), blurRadius: 16),
  ];
}

/// Colori dell'inchiostro disponibili per firme e testi sul PDF.
class InkColors {
  static const blue = Color(0xFF1D3FBF);
  static const black = Color(0xFF111111);

  static Color fromName(String name) => name == 'black' ? black : blue;
  static String nameOf(Color c) => c.toARGB32() == black.toARGB32() ? 'black' : 'blue';
}

/// Colori del foglio bianco su cui si disegna o si scrive la firma (uguale nei due temi).
class SignaturePadColors {
  static const baseline = Color(0xFFD5D9E0);
  static const hint = Color(0xFF7C8290); // 4:1 sul bianco
  static const placeholder = Color(0xFFB8BEC8);
}
