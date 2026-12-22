import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/framed_app_bar.dart';
import '../../core/widgets/ink_illustrations.dart';
import '../../core/widgets/page_frame.dart';
import 'new_signature_sheet.dart';
import 'signature_model.dart';
import 'signature_repository.dart';
import 'widgets/save_signature_dialog.dart';
import 'widgets/signature_image.dart';

/// Libreria firme: le firme sono grandi e protagoniste.
class SignaturesPage extends StatelessWidget {
  const SignaturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final repo = services.signatures;
    final lock = services.lock;
    return ListenableBuilder(
      listenable: lock,
      builder: (context, _) => lock.isLocked ? _Locked(onUnlock: lock.unlock) : _scaffold(context, repo),
    );
  }

  Widget _scaffold(BuildContext context, SignatureRepository repo) {
    return Scaffold(
      appBar: FramedAppBar(title: Text(tr('Firme')), maxWidth: 1040),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          if (repo.isEmpty) {
            return EmptyState(
              icon: Icons.gesture,
              illustration: Container(
                width: 260,
                height: 120,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                // Foglio bianco con ombra e ghirigoro nel blu dell'inchiostro (anche nel tema scuro).
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: paperShadow(context),
                ),
                child: const SignatureFlourish(color: InkColors.blue),
              ),
              title: tr('Crea la tua firma'),
              message: tr('Disegnala, importala da una foto o scrivila. Resta solo su questo dispositivo.'),
              actions: [
                FilledButton.icon(
                  onPressed: () => showNewSignatureSheet(context),
                  icon: const Icon(Icons.add),
                  label: Text(tr('Nuova firma')),
                ),
                OutlinedButton(
                  onPressed: () => showNewSignatureSheet(context, initialKind: SignatureKind.initials),
                  child: Text(tr('Nuova sigla')),
                ),
              ],
            );
          }
          // "Nuova firma" e "Nuova sigla" stanno nell'intestazione di ogni sezione.
          return PageFrame(maxWidth: 1040, child: _Library(repo: repo));
        },
      ),
    );
  }
}

class _Library extends StatelessWidget {
  const _Library({required this.repo});
  final SignatureRepository repo;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1100 ? 3 : (width >= 640 ? 2 : 1);
    final sections = [
      // Non "Firme" come il titolo della pagina, che sarebbe ripetuto.
      (SignatureKind.signature, tr('Le tue firme'), repo.ofKind(SignatureKind.signature)),
      (SignatureKind.initials, tr('Sigle'), repo.ofKind(SignatureKind.initials)),
    ];
    return CustomScrollView(
      slivers: [
        for (final (kind, title, items) in sections) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(child: Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleMedium))),
                  TextButton.icon(
                    onPressed: () => showNewSignatureSheet(context, initialKind: kind),
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(kind == SignatureKind.initials ? tr('Nuova sigla') : tr('Nuova firma')),
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Text(
                  kind == SignatureKind.initials
                      ? tr('Nessuna sigla. Serve per siglare tutte le pagine in un tocco.')
                      : tr('Nessuna firma.'),
                  style: TextStyle(color: AppColors.of(context).secondary),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                // Schede più basse sul telefono (se ne vedono di più); le sigle, piccole, due per riga.
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: kind == SignatureKind.initials && columns == 1 ? 2 : columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: columns == 1 ? (kind == SignatureKind.initials ? 150 : 180) : (kind == SignatureKind.initials ? 200 : 230),
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => SignatureCard(signature: items[i], repo: repo),
                  childCount: items.length,
                ),
              ),
            ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

enum _Action { rename, makeDefault, delete }

class SignatureCard extends StatelessWidget {
  const SignatureCard({super.key, required this.signature, required this.repo});

  final Signature signature;
  final SignatureRepository repo;

  Future<void> _onAction(BuildContext context, _Action a) async {
    switch (a) {
      case _Action.rename:
        final name = await showSaveSignatureDialog(
          context,
          kind: signature.kind,
          existingCount: 0,
          initial: signature.name,
          title: tr('Rinomina'),
        );
        if (name != null) await repo.rename(signature.id, name);
      case _Action.makeDefault:
        await repo.setDefault(signature.id);
      case _Action.delete:
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(tr('Eliminare "{0}"?', [signature.name])),
            content: Text(tr("L'eliminazione non si può annullare.")),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('Annulla'))),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.of(context).danger),
                onPressed: () => Navigator.pop(context, true),
                child: Text(tr('Elimina')),
              ),
            ],
          ),
        );
        if (ok == true) await repo.remove(signature.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: SignatureImage(signature: signature, padding: const EdgeInsets.all(20))),
          Divider(height: 1, color: c.line),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(signature.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
                ),
                if (signature.isDefault)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.successContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, size: 14, color: c.success),
                        const SizedBox(width: 4),
                        Text(tr('Predefinita'), style: TextStyle(color: c.success, fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                PopupMenuButton<_Action>(
                  tooltip: tr('Opzioni'),
                  onSelected: (a) => _onAction(context, a),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: _Action.rename, child: Text(tr('Rinomina'))),
                    if (!signature.isDefault) PopupMenuItem(value: _Action.makeDefault, child: Text(tr('Imposta predefinita'))),
                    PopupMenuItem(value: _Action.delete, child: Text(tr('Elimina'))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Locked extends StatelessWidget {
  const _Locked({required this.onUnlock});
  final Future<bool> Function() onUnlock;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Firme'))),
        body: EmptyState(
          icon: Icons.lock_outline,
          title: tr('Firme protette'),
          message: tr('Sblocca con impronta, volto o PIN per vedere e usare le tue firme.'),
          actions: [
            FilledButton.icon(onPressed: onUnlock, icon: const Icon(Icons.lock_open), label: Text(tr('Sblocca'))),
          ],
        ),
      );
}
