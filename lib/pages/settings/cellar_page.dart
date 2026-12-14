import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/cellar_model.dart';
import '../../utilities/ploc_import.dart';
import '../../utilities/toast_notifier.dart';
import '../../utilities/wine_pairing.dart';
import '../../widgets/cellar_widgets/wine_tile.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/core_widgets/empty_state.dart';
import '../../widgets/core_widgets/icon_menu_item.dart';

/// Read-only copy of the PLOC cellar: import (replaces everything), list, delete.
class CellarPage extends StatefulWidget {
  const CellarPage({super.key});

  @override
  State<CellarPage> createState() => _CellarPageState();
}

class _CellarPageState extends State<CellarPage> {
  /// Cellars left out of the wine suggestions (all used by default).
  final Set<String> _excluded = DatabaseMgr().localMgr.loadExcludedCellars();

  Future<void> _toggleCellar(String cellar, bool used) async {
    setState(() => used ? _excluded.remove(cellar) : _excluded.add(cellar));
    await DatabaseMgr().localMgr.saveExcludedCellars(_excluded);
  }

  /// "Cellars used for pairings": one checkbox per cellar of the import.
  List<Widget> _cellarChoice(BuildContext context, List<CellarWine> wines) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final Map<String, int> counts = {};
    for (final w in wines) {
      for (final c in w.cellars) {
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    // wines without location last
    final names = counts.keys.toList()
      ..sort((a, b) => a == CellarWine.noCellar ? 1 : b == CellarWine.noCellar ? -1 : a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Text(s.cellar_used_for_pairing, style: theme.textTheme.displayMedium),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Text(s.cellar_used_for_pairing_help, style: theme.textTheme.bodyMedium),
      ),
      for (final name in names)
        CheckboxListTile(
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          value: !_excluded.contains(name),
          title: Text(name == CellarWine.noCellar ? s.cellar_no_location : name, style: theme.textTheme.bodyLarge),
          subtitle: Text(s.cellar_wines_count(counts[name]!)),
          onChanged: (v) => _toggleCellar(name, v ?? true),
        ),
      const Divider(),
    ];
  }

  static const List<String> _colorOrder = ['rouge', 'blanc', 'rose', 'effervescent', 'liquoreux', 'mute', 'orange'];

  Future<void> _import(BuildContext context) async {
    final s = S.of(context);
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );
    if (result == null || !context.mounted) return;

    String? winesCsv, cellarCsv;
    for (final file in result.files) {
      if (file.bytes == null) continue;
      final String text = PlocImport.decode(file.bytes!);
      if (PlocImport.isWinesFile(text)) {
        winesCsv = text;
      } else if (PlocImport.isCellarFile(text)) {
        cellarCsv = text;
      }
    }
    if (winesCsv == null) {
      ToastNotifier().showWarning(s.cellar_import_no_wines_file);
      return;
    }
    final wines = PlocImport.buildCellar(winesCsv, cellarCsv: cellarCsv);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.cellar_import,
      action: s.cellar_import_replace,
      description: Text(s.cellar_import_confirm(wines.length), textAlign: TextAlign.center),
    );
    if (ok != true) return;
    if (await DatabaseMgr().remoteMgr.importCellar(wines)) {
      ToastNotifier().showSuccess(s.cellar_import_done(wines.length));
    } else {
      ToastNotifier().showError(s.cellar_import_failed);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.cellar_delete,
      action: s.remove_button,
      destructive: true,
      description: Text(s.cellar_delete_confirm, textAlign: TextAlign.center),
    );
    if (ok == true && !await DatabaseMgr().remoteMgr.deleteCellar()) {
      ToastNotifier().showError(s.connexion_needed2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);

    return ValueListenableBuilder<Box<Cellar>>(
      valueListenable: DatabaseMgr().localMgr.cellarListenable(),
      builder: (context, _, _) {
        final Cellar? cellar = DatabaseMgr().localMgr.getCellar();
        final wines = [...?cellar?.wines]
          ..sort((a, b) {
            int order(CellarWine w) {
              final int i = _colorOrder.indexOf(WinePairing.normalizeColor(w.color));
              return i < 0 ? _colorOrder.length : i;
            }
            final int byColor = order(a).compareTo(order(b));
            return byColor != 0 ? byColor : (a.vintageYear ?? 9999).compareTo(b.vintageYear ?? 9999);
          });

        return Scaffold(
          appBar: AppBar(
            title: Text(s.cellar_title),
            actions: [
              if (cellar != null)
                PopupMenuButton<String>(
                  onSelected: (_) => _delete(context),
                  itemBuilder: (_) => [
                    iconMenuItem(context, value: 'delete', label: s.cellar_delete, icon: FontAwesomeIcons.trashCan),
                  ],
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _import(context),
            icon: const FaIcon(FontAwesomeIcons.fileImport),
            label: Text(s.cellar_import),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(s.cellar_description, style: theme.textTheme.bodyLarge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(s.cellar_how_to, style: theme.textTheme.bodyMedium),
              ),
              if (cellar == null)
                EmptyState(message: s.cellar_empty, icon: FontAwesomeIcons.wineBottle)
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    '${s.cellar_wines_count(wines.length)}'
                    '${cellar.importDate != null ? ' · ${s.cellar_imported_on(DateFormat.yMMMd(LocaleMgr.getLocale(context)).format(cellar.importDate!.toLocal()))}' : ''}',
                    style: theme.textTheme.displayMedium,
                  ),
                ),
                ..._cellarChoice(context, wines),
                ...wines.map((w) => WineTile(wine: w)),
              ],
            ],
          ),
        );
      },
    );
  }
}
