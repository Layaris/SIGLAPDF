import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sigla/core/app_services.dart';
import 'package:sigla/core/theme/app_theme.dart';

Widget wrapWithServices(AppServices services, Widget child) => AppScope(
      services: services,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('it', 'IT'),
        supportedLocales: const [Locale('it', 'IT')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    );

/// PNG valido 4×2 con un pixel blu.
Uint8List tinyPng() {
  final im = img.Image(width: 4, height: 2, numChannels: 4);
  im.setPixelRgba(1, 1, 30, 60, 200, 255);
  return Uint8List.fromList(img.encodePng(im));
}

/// Tocca uno strumento della barra dell'editor, scorrendola fin quando è visibile.
Future<void> tapTool(WidgetTester tester, Finder tool) async {
  final bar = find.descendant(of: find.byKey(const PageStorageKey('editor-toolbar')), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(tool, 120, scrollable: bar);
  await tester.pumpAndSettle();
  await tester.tap(tool);
}
