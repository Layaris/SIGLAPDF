import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../../core/utils/pdf_coords.dart';
import '../../../services/field_detection/field_detector.dart';
import '../../../services/field_detection/field_kind.dart';
import '../../../services/field_detection/label_dictionary.dart';
import '../../../services/pdf_service.dart';
import '../../profile/profile_model.dart';
import '../models/placed_element.dart';

/// Proposta di compilazione mostrata nell'anteprima: l'utente la conferma, corregge o scarta.
class FillProposal {
  FillProposal({required this.field, required this.value, this.include = true});

  final DetectedField field;
  String value;
  bool include;

  bool get isSignature => field.kind == FieldKind.signature;
  // Un campo "sesso" senza caselle (es. "Sesso (M/F): ____") si compila come testo.
  bool get isChoice => field.kind.isChoice && field.options.isNotEmpty;
}

/// Opzione proposta per un campo a scelta: quella che corrisponde a [value] (es. "M"), se c'è.
String matchChoice(DetectedField f, String value) {
  final v = value.trim().toLowerCase();
  if (v.isEmpty) return '';
  for (final o in f.options) {
    final l = o.label.toLowerCase();
    if (l == v || l.startsWith(v) || (v == 'm' && l.startsWith('masch')) || (v == 'f' && l.startsWith('femm'))) return o.label;
  }
  return '';
}

/// Se l'etichetta è già il tipo di strada ("Via ____"), il valore non lo ripete ("Via Via Roma 1" → "Roma 1").
String stripStreetType(String label, String value) {
  const types = {'via', 'viale', 'piazza', 'piazzale', 'corso', 'largo', 'vicolo', 'strada', 'contrada'};
  final l = normalizeForMatching(label.trim());
  if (!types.contains(l)) return value;
  final m = RegExp(r'^\s*(\S+)\s+(.+)$').firstMatch(value);
  if (m == null || normalizeForMatching(m.group(1)!) != l) return value;
  return m.group(2)!.trim();
}

/// Valore proposto per un campo con un profilo: tipo di dato, opzione da spuntare, dati personalizzati.
String proposalValue(DetectedField f, Profile profile, {required String today}) {
  var v = f.kind.proposedValue(profile, today: today);
  if (f.kind.isChoice && f.options.isNotEmpty) v = matchChoice(f, v);
  if (f.kind == FieldKind.address) v = stripStreetType(f.label, v);
  if (f.kind == FieldKind.custom) {
    final key = customKeyId(f.label);
    v = profile.custom.where((c) => customKeyId(c.key) == key).firstOrNull?.value ?? '';
  }
  return v;
}

/// Crea le proposte dai campi trovati. I campi senza valore nel profilo partono esclusi.
List<FillProposal> buildProposals(List<DetectedField> fields, Profile profile, {required String today, bool hasSignature = false}) {
  final sorted = [...fields]..sort((a, b) {
      final p = a.page.compareTo(b.page);
      if (p != 0) return p;
      final y = a.rect.y.compareTo(b.rect.y);
      return y != 0 ? y : a.rect.x.compareTo(b.rect.x);
    });
  return [
    for (final f in sorted)
      () {
        final v = proposalValue(f, profile, today: today);
        final include = f.kind == FieldKind.signature ? hasSignature : v.isNotEmpty;
        return FillProposal(field: f, value: v, include: include);
      }(),
  ];
}

/// Converte le proposte confermate in elementi da aggiungere all'editor.
List<PlacedElement> proposalsToElements(
  List<FillProposal> proposals, {
  required List<PdfPageInfo> pages,
  required int color,
  Uint8List? signaturePng,
  double signatureAspect = 3,
}) {
  final out = <PlacedElement>[];
  for (final p in proposals) {
    if (!p.include) continue;
    final f = p.field;
    if (f.page < 0 || f.page >= pages.length) continue;
    final size = pages[f.page].visual;
    final r = f.rect.toRect(size);
    if (p.isSignature) {
      if (signaturePng == null) continue;
      // Altezza comoda per una firma, larghezza dentro lo spazio trovato.
      var h = (r.height * 2.4).clamp(24.0, 56.0);
      var w = h * signatureAspect;
      if (w > r.width && r.width > 40) {
        w = r.width;
        h = w / signatureAspect;
      }
      final rect = Rect.fromLTWH(r.left, r.bottom - h * 0.8, w, h);
      out.add(PlacedElement(
        id: '',
        type: ElementType.signature,
        page: f.page,
        rect: NormRect.fromRect(rect, size).clamped(),
        image: signaturePng,
      ));
      continue;
    }
    if (p.isChoice) {
      // Spunta sulla casella dell'opzione scelta.
      final opt = f.options.where((o) => o.label == p.value).firstOrNull;
      if (opt == null) continue;
      final box = opt.rect.toRect(size);
      final side = math.max(box.width, box.height).clamp(8.0, 18.0);
      final sq = Rect.fromCenter(center: box.center, width: side, height: side);
      out.add(PlacedElement(id: '', type: ElementType.check, page: f.page, rect: NormRect.fromRect(sq, size).clamped(minSize: 0.005), color: color));
      continue;
    }
    final text = p.value.trim();
    if (text.isEmpty) continue;
    // Il testo sta sopra la linea, grande circa come l'etichetta (riquadro 1,35× la riga, max 22 pt).
    final h = math.min(r.height * 1.35, 22.0);
    final rect = Rect.fromLTWH(r.left + 2, r.bottom - h, math.max(r.width - 2, 10), h);
    out.add(PlacedElement(
      id: '',
      type: ElementType.text,
      page: f.page,
      rect: NormRect.fromRect(rect, size).clamped(),
      text: text,
      color: color,
    ));
  }
  return out;
}

/// Valori AcroForm proposti dal profilo per i campi ancora vuoti, in base al nome del campo.
/// Testi: il dato del profilo. Liste e pulsanti di scelta (provincia, sesso…): l'opzione corrispondente.
/// Le caselle (es. consensi) non si spuntano mai da sole.
Map<String, String> acroFormValuesFromProfile(List<FormFieldInfo> fields, Map<String, String> current, Profile profile, {required String today}) {
  final out = <String, String>{};
  for (final f in fields) {
    if (!f.isFillable) continue;
    if (f.kind == FormFieldKind.checkbox) continue;
    if ((current[f.name] ?? '').trim().isNotEmpty) continue;
    final kind = kindForFieldName(f.name);
    if (kind == null || kind == FieldKind.signature) continue;
    var v = kind.proposedValue(profile, today: today);
    // Campo indirizzo su più righe: indirizzo completo.
    if (kind == FieldKind.address && f.multiline) {
      v = [profile[ProfileField.address], [profile[ProfileField.zip], profile[ProfileField.city]].where((s) => s.isNotEmpty).join(' '),
        if (profile[ProfileField.province].isNotEmpty) '(${profile[ProfileField.province].toUpperCase()})'].where((s) => s.isNotEmpty).join(' ');
    }
    if (v.isEmpty) continue;
    if (f.kind == FormFieldKind.text) {
      out[f.name] = v;
    } else if (f.options.isNotEmpty) {
      final match = _matchOption(f.options, v);
      if (match != null) out[f.name] = match;
    }
  }
  return out;
}

/// Opzione di una lista che corrisponde a un valore ("BO" ~ "Bologna (BO)", "F" ~ "Femmina").
String? _matchOption(List<String> options, String value) {
  final v = normalizeForMatching(value.trim());
  for (final o in options) {
    if (normalizeForMatching(o.trim()) == v) return o;
  }
  for (final o in options) {
    final n = normalizeForMatching(o.trim());
    if (v.length == 1 && n.startsWith(v)) return o; // M/F
    if (v.length == 2 && RegExp('\\($v\\)').hasMatch(n)) return o; // sigla di provincia tra parentesi
  }
  return null;
}
