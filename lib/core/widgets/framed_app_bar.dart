import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Barra in alto allineata alla colonna del contenuto: su tablet e computer il contenuto è centrato
/// (largo al massimo [maxWidth], vedi PageFrame) e il titolo parte dallo stesso bordo, invece di
/// restare attaccato al bordo della finestra.
class FramedAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FramedAppBar({super.key, required this.title, this.actions = const [], this.maxWidth = 760});

  final Widget title;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final inset = math.max(0.0, (box.maxWidth - maxWidth) / 2);
          return AppBar(
            titleSpacing: NavigationToolbar.kMiddleSpacing + inset,
            title: title,
            actions: [...actions, SizedBox(width: inset)],
          );
        },
      );
}
