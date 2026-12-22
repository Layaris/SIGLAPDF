import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/danger_button.dart';

/// Chiede conferma prima di chiudere una pagina con una firma non salvata
/// (tasto indietro, gesto o freccia nella barra).
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({super.key, required this.dirty, required this.child});

  /// Vero se c'è qualcosa che andrebbe perso.
  final bool dirty;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(tr('Eliminare la firma?')),
            content: Text(tr('Non l\'hai ancora salvata.')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Continua'))),
              DangerButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Elimina'))),
            ],
          ),
        );
        if (ok == true) nav.pop();
      },
      child: child,
    );
  }
}
