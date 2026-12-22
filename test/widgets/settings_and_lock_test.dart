import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigla/core/app_services.dart';
import 'package:sigla/features/backup/backup_dialogs.dart';
import 'package:sigla/features/documents/editor/editor_controller.dart';
import 'package:sigla/features/documents/editor/editor_page.dart';
import 'package:sigla/features/settings/settings_page.dart';
import 'package:sigla/features/settings/signature_lock.dart';
import 'package:sigla/features/signatures/signatures_page.dart';
import 'package:sigla/services/pdf_service.dart';

import '../pdf_fixtures.dart';
import '../test_helpers.dart';
import 'editor_page_test.dart' show fakeRaster;

class FakeAuth implements Authenticator {
  FakeAuth({this.available = true, this.answer = true});
  bool available;
  bool answer;
  int calls = 0;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<bool> authenticate(String reason) async {
    calls++;
    return answer;
  }
}

void main() {
  test('blocco firme: attiva, si richiude, sblocca solo con autenticazione', () async {
    final auth = FakeAuth();
    final s = AppServices.inMemory(auth: auth);
    final lock = s.lock;
    expect(lock.isLocked, isFalse);
    expect(await lock.setEnabled(true), isTrue);
    expect(s.settings.value.biometricLock, isTrue);
    expect(lock.isLocked, isFalse, reason: 'appena attivato resta sbloccato');
    lock.lock();
    expect(lock.isLocked, isTrue);
    auth.answer = false;
    expect(await lock.unlock(), isFalse);
    expect(lock.isLocked, isTrue);
    auth.answer = true;
    expect(await lock.unlock(), isTrue);
    expect(lock.isLocked, isFalse);
    // Senza biometria disponibile non si attiva.
    final s2 = AppServices.inMemory(auth: FakeAuth(available: false));
    expect(await s2.lock.setEnabled(true), isFalse);
    // Se il dispositivo perde impronta/PIN, il blocco si può comunque spegnere.
    auth.available = false;
    expect(await lock.setEnabled(false), isTrue);
    expect(s.settings.value.biometricLock, isFalse);
    // Sul web è sempre disattivato.
    final web = AppServices.inMemory(isWeb: true);
    await web.settings.update((x) => x.copyWith(biometricLock: true));
    expect(web.lock.isLocked, isFalse);
    expect(await web.lock.setEnabled(true), isFalse);
  });

  test('blocco firme: le uscite brevi non richiudono, quelle lunghe sì', () async {
    var now = DateTime(2026, 1, 1, 10);
    final s = AppServices.inMemory(auth: FakeAuth());
    final lock = SignatureLock(s.settings, FakeAuth(), isWeb: false, clock: () => now);
    expect(await lock.setEnabled(true), isTrue);
    lock.onHidden();
    now = now.add(const Duration(seconds: 10));
    lock.onShown();
    expect(lock.isLocked, isFalse, reason: 'scelta di un file: 10 s');
    lock.onHidden();
    now = now.add(const Duration(minutes: 2));
    lock.onShown();
    expect(lock.isLocked, isTrue);
  });

  testWidgets('firme bloccate: schermata di sblocco', (tester) async {
    final auth = FakeAuth();
    final s = AppServices.inMemory(auth: auth);
    await s.lock.setEnabled(true);
    s.lock.lock();
    await tester.pumpWidget(wrapWithServices(s, const SignaturesPage()));
    expect(find.text('Firme protette'), findsOneWidget);
    await tester.tap(find.text('Sblocca'));
    await tester.pumpAndSettle();
    expect(find.text('Crea la tua firma'), findsOneWidget);
  });

  testWidgets('esporta backup con le firme bloccate: serve l\'autenticazione', (tester) async {
    final auth = FakeAuth();
    final s = AppServices.inMemory(auth: auth);
    await s.lock.setEnabled(true);
    s.lock.lock();
    await tester.pumpWidget(wrapWithServices(
      s,
      Builder(builder: (context) => TextButton(onPressed: () => exportBackupFlow(context), child: const Text('esporta'))),
    ));
    auth.answer = false;
    await tester.tap(find.text('esporta'));
    await tester.pumpAndSettle();
    expect(find.text('Proteggi il backup'), findsNothing, reason: 'senza impronta/PIN niente backup delle firme');
    auth.answer = true;
    await tester.tap(find.text('esporta'));
    await tester.pumpAndSettle();
    expect(find.text('Proteggi il backup'), findsOneWidget);
  });

  testWidgets('impostazioni: tema, inchiostro, AI con avviso, nota legale', (tester) async {
    final s = AppServices.inMemory();
    await tester.pumpWidget(wrapWithServices(s, const SettingsPage()));
    await tester.tap(find.text('Scuro'));
    await tester.pump();
    expect(s.settings.value.themeMode, ThemeMode.dark);
    await tester.tap(find.text('Nero'));
    await tester.pump();
    expect(s.settings.value.inkColor, 'black');

    await tester.scrollUntilVisible(find.text('Usa il riconoscimento AI'), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Usa il riconoscimento AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usa il riconoscimento AI'));
    await tester.pumpAndSettle();
    expect(s.settings.value.aiEnabled, isTrue);
    expect(find.textContaining('Google Gemini, NanoGPT o Anthropic'), findsOneWidget);
    expect(find.textContaining('Google può usare i contenuti'), findsOneWidget, reason: 'avviso sul livello gratuito di Gemini');
    // Automatico: compaiono i tre servizi, nell'ordine in cui si provano.
    await tester.scrollUntilVisible(find.widgetWithText(TextField, 'Chiave API Google Gemini'), 200, scrollable: find.byType(Scrollable).first);
    await tester.enterText(find.widgetWithText(TextField, 'Chiave API Google Gemini'), ' AIza-1 ');
    await tester.scrollUntilVisible(find.widgetWithText(TextField, 'Chiave API Anthropic (Claude)'), 200, scrollable: find.byType(Scrollable).first);
    await tester.enterText(find.widgetWithText(TextField, 'Chiave API Anthropic (Claude)'), ' sk-ant-123 ');
    expect(s.settings.value.aiApiKey, 'sk-ant-123');
    expect(s.settings.value.geminiApiKey, 'AIza-1');
    expect(s.settings.value.aiModel, 'claude-haiku-5-5');
    expect(s.settings.value.aiChain.map((a) => a.provider.name), ['gemini', 'anthropic']);
    expect(find.widgetWithText(TextField, 'Chiave API NanoGPT'), findsOneWidget);

    await tester.scrollUntilVisible(find.textContaining('firma elettronica semplice'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('eIDAS'), findsOneWidget);
    expect(find.text('Esporta backup'), findsOneWidget);
  });

  testWidgets('editor: con AI attiva chiede il motore e serve la chiave', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1000));
    final s = AppServices.inMemory();
    await s.settings.update((x) => x.copyWith(aiEnabled: true));
    final bytes = buildUnmarkedFormPdf();
    await tester.pumpWidget(wrapWithServices(
      s,
      EditorPage(
        controller: EditorController(fileName: 'm.pdf', bytes: bytes, info: const PdfService().inspect(bytes)),
        rasterizer: fakeRaster,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compila'));
    await tester.pumpAndSettle();
    expect(find.text('Come cercare i campi?'), findsOneWidget);
    // Senza chiave la voce AI è spenta e dice dove inserirla.
    expect(find.textContaining('Manca la chiave'), findsOneWidget);
    expect(tester.widget<ListTile>(find.widgetWithText(ListTile, 'AI avanzata')).enabled, isFalse);
    await tester.binding.setSurfaceSize(null);
  });
}
