import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Pulsante pieno rosso per le conferme che cancellano qualcosa ("Elimina", "Cancella").
class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.onPressed, required this.child});
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return FilledButton(
      style: FilledButton.styleFrom(backgroundColor: s.error, foregroundColor: s.onError),
      onPressed: onPressed,
      child: child,
    );
  }
}

/// Chiede conferma prima di un'azione che cancella. Vero se confermata.
Future<bool> confirmDanger(BuildContext context, {required String title, required String message, required String action}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Annulla'))),
        DangerButton(onPressed: () => Navigator.pop(ctx, true), child: Text(action)),
      ],
    ),
  );
  return ok == true;
}
