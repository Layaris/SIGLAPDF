import 'package:flutter/widgets.dart';

/// Raggi degli angoli: pochi valori, sempre gli stessi.
class Radii {
  /// Distintivi, miniature.
  static const xs = 6.0;

  /// Campi di testo, menu, pulsanti degli strumenti.
  static const sm = 10.0;

  /// Schede, gruppi di voci.
  static const md = 14.0;

  /// Dialoghi e fogli dal basso.
  static const lg = 24.0;

  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
}

/// Spaziature (multipli di 4).
class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}
