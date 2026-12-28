import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:diacritic/diacritic.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../widgets/core_widgets/my_text_field.dart';
import '../../database/database_mgr.dart';
import '../../database/hive_db.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/local_model.dart';
import '../../models/shopping_model.dart';
import '../../utilities/aisle_resolver.dart';
import '../../utilities/recipe_import_parser.dart';
import '../../utilities/shopping_merger.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import 'shopping_aisles_page.dart';
import 'shopping_list_share_page.dart';
import '../../widgets/core_widgets/neutral_style.dart';
import '../../widgets/core_widgets/icon_menu_item.dart';
import '../../widgets/core_widgets/empty_state.dart';

class ShoppingListPage extends StatefulWidget {
  final String listId;

  const ShoppingListPage({super.key, required this.listId});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final TextEditingController _newItem = TextEditingController();
  bool _byAisle = true;

  HiveConnector get _localMgr => DatabaseMgr().localMgr;

  @override
  void dispose() {
    _newItem.dispose();
    super.dispose();
  }

  static String _sortKey(String s) => removeDiacritics(s.toLowerCase());

  // ── Actions ────────────────────────────────────────────────────────

  Future<void> _addTypedItem(ShoppingList list) async {
    final String text = _newItem.text.trim();
    if (text.isEmpty) return;
    final String locale = LocaleMgr.getLocale(context);
    final parsed = RecipeImportParser(Unit(locale)).parseLine(text);
    final String name = parsed.name.isNotEmpty ? parsed.name : text;
    final candidate = ShoppingCandidate(
      name: name,
      quantity: parsed.quantity,
      // "2 sachets de levure": lists accept free units
      unit: parsed.unsupportedUnit ?? parsed.unit,
      aisle: AisleResolver.current(locale).aisleFor(name),
    );
    final int? count = await addCandidatesToShoppingList(context, list, [candidate]);
    if (count != null) _newItem.clear();
  }

  Future<void> _toggle(ShoppingList list, ShoppingItem item) async {
    await _localMgr.upsertShoppingItems(list.id, [item.copy()..checked = !item.checked]);
  }

  Future<void> _delete(ShoppingList list, ShoppingItem item) async {
    final ShoppingItem backup = item.copy();
    await _localMgr.deleteShoppingItems(list.id, [item.id]);
    if (!mounted) return;
    final s = S.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(s.shopping_item_deleted),
        action: SnackBarAction(
          label: s.shopping_undo,
          onPressed: () => _localMgr.upsertShoppingItems(list.id, [backup]),
        ),
      ));
  }

  Future<void> _onMenu(ShoppingList list, String action) async {
    final s = S.of(context);
    switch (action) {
      case 'remove_checked':
        await _localMgr.deleteShoppingItems(list.id, list.items.where((i) => i.checked).map((i) => i.id).toList());
      case 'clear':
        final bool? ok = await showAlertDialog(
          destructive: true,
          context: context,
          title: s.shopping_clear,
          action: s.remove_button,
          description: Text(s.shopping_clear_confirm, textAlign: TextAlign.center),
        );
        if (ok == true) {
          await _localMgr.deleteShoppingItems(list.id, list.items.map((i) => i.id).toList());
        }
      case 'export':
        await _exportCsv(list);
      case 'aisles':
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShoppingAislesPage()));
        if (mounted) setState(() {});
    }
  }

  Future<void> _exportCsv(ShoppingList list) async {
    final s = S.of(context);
    final String name = shoppingListDisplayName(context, list);
    String cell(String v) => '"${v.replaceAll('"', '""')}"';
    final lines = [s.shopping_csv_header];
    for (final i in _sorted(list.items, byAisle: true)) {
      lines.add([
        cell(i.aisle),
        cell(i.name),
        // "1,5" in French: spreadsheets read the number with the system separator
        formatShoppingQuantity(i.quantity, 'none', LocaleMgr.getLocale(context)),
        cell(i.unit == 'none' ? '' : i.unit),
        i.checked ? 'x' : '',
        cell(i.sources.map((src) => src.recipeName).toSet().join(', ')),
      ].join(';'));
    }
    // BOM: spreadsheets then read the accents correctly
    final bytes = utf8.encode('﻿${lines.join('\r\n')}\r\n');
    try {
      final String? path = await FilePicker.platform.saveFile(
        dialogTitle: s.shopping_export_csv,
        fileName: '${name.isEmpty ? 'shopping' : name}.csv',
        bytes: bytes,
      );
      // the web download returns no path
      if (path != null || kIsWeb) ToastNotifier().showSuccess(s.shopping_csv_exported);
    } catch (e) {
      ToastNotifier().showError(e.toString());
    }
  }

  Future<void> _openShare(ShoppingList list) async {
    final navigator = Navigator.of(context);
    final left = await navigator.push(
      MaterialPageRoute(builder: (_) => ShoppingListSharePage(listId: list.id)),
    );
    if (left == true && mounted) navigator.pop();
  }

  Future<void> _edit(ShoppingList list, ShoppingItem item) async {
    final ShoppingItem? edited = await showDialog<ShoppingItem>(
      context: context,
      builder: (_) => _ItemEditDialog(item: item, aisles: AisleResolver.current(LocaleMgr.getLocale(context)).aisles),
    );
    if (edited == null) return;
    if (edited.aisle != item.aisle) await AisleResolver.learn(edited.name, edited.aisle);
    await _localMgr.upsertShoppingItems(list.id, [edited]);
  }

  // ── Ordering ───────────────────────────────────────────────────────

  List<ShoppingItem> _sorted(List<ShoppingItem> items, {required bool byAisle}) {
    final List<String> aisles = AisleResolver.current(LocaleMgr.getLocale(context)).aisles;
    int aisleIndex(String a) {
      final int i = aisles.indexOf(a);
      return i >= 0 ? i : aisles.length;
    }

    return [...items]..sort((a, b) {
      if (byAisle) {
        final int byIndex = aisleIndex(a.aisle).compareTo(aisleIndex(b.aisle));
        if (byIndex != 0) return byIndex;
        final int byName = _sortKey(a.aisle).compareTo(_sortKey(b.aisle));
        if (byName != 0) return byName;
      }
      return _sortKey(a.name).compareTo(_sortKey(b.name));
    });
  }

  // ── UI ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ValueListenableBuilder<Box<ShoppingList>>(
      valueListenable: _localMgr.shoppingListsListenable(),
      builder: (context, _, _) {
        final ShoppingList? list = _localMgr.getShoppingList(widget.listId);
        if (list == null) {
          // deleted (or left) meanwhile
          return Scaffold(appBar: AppBar(), body: Center(child: Text(s.shopping_empty)));
        }
        final bool canWrite = list.canWrite(_localMgr.getUserId());

        final toBuy = _sorted(list.items.where((i) => !i.checked).toList(), byAisle: _byAisle);
        final inCart = _sorted(list.items.where((i) => i.checked).toList(), byAisle: false);

        final List<Widget> rows = [];
        String? currentAisle;
        for (final item in toBuy) {
          if (_byAisle && item.aisle != currentAisle) {
            currentAisle = item.aisle;
            rows.add(_sectionHeader(context, item.aisle.isEmpty ? AisleResolver.current(LocaleMgr.getLocale(context)).otherAisle : item.aisle));
          }
          rows.add(_itemTile(context, list, item, canWrite));
        }
        if (inCart.isNotEmpty) {
          rows.add(_sectionHeader(context, "${s.shopping_in_cart} (${inCart.length})"));
          rows.addAll(inCart.map((i) => _itemTile(context, list, i, canWrite)));
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(shoppingListDisplayName(context, list)),
            actions: [
              if (!list.personal)
                IconButton(
                  tooltip: s.shopping_share,
                  icon: Icon(list.users.length > 1 ? FontAwesomeIcons.userGroup : FontAwesomeIcons.userPlus),
                  onPressed: () => _openShare(list),
                ),
              IconButton(
                tooltip: _byAisle ? s.shopping_sort_alpha : s.shopping_group_by_aisle,
                icon: Icon(_byAisle ? FontAwesomeIcons.arrowDownAZ : FontAwesomeIcons.layerGroup),
                onPressed: () => setState(() => _byAisle = !_byAisle),
              ),
              PopupMenuButton<String>(
                onSelected: (a) => _onMenu(list, a),
                itemBuilder: (_) => [
                  if (canWrite) ...[
                    iconMenuItem(context, value: 'remove_checked', label: s.shopping_remove_checked, icon: FontAwesomeIcons.listCheck),
                    iconMenuItem(context, value: 'clear', label: s.shopping_clear, icon: FontAwesomeIcons.trashCan),
                  ],
                  iconMenuItem(context, value: 'export', label: s.shopping_export_csv, icon: FontAwesomeIcons.fileCsv),
                  iconMenuItem(context, value: 'aisles', label: s.shopping_manage_aisles, icon: FontAwesomeIcons.layerGroup),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => DatabaseMgr().synchronization.sync(),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                if (canWrite)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: MyTextField(
                      label: s.shopping_add_item_hint,
                      icon: FontAwesomeIcons.cartPlus,
                      textEditingController: _newItem,
                      textCapitalization: TextCapitalization.sentences,
                      suffixIcon: FontAwesomeIcons.plus,
                      bSubmitOnSuffixIconPressed: true,
                      onSubmit: () => _addTypedItem(list),
                    ),
                  ),
                if (list.items.isEmpty)
                  EmptyState(message: s.shopping_empty, icon: FontAwesomeIcons.basketShopping),
                ...rows,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionHeader(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(title, style: Theme.of(context).textTheme.displayMedium),
  );

  Widget _itemTile(BuildContext context, ShoppingList list, ShoppingItem item, bool canWrite) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final TextStyle style = item.checked
        ? textStyle.copyWith(decoration: TextDecoration.lineThrough, color: theme.disabledColor)
        : textStyle;
    final Set<String> recipes = item.sources.map((src) => src.recipeName).where((n) => n.isNotEmpty).toSet();

    final tile = ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 8, right: 4),
      leading: Checkbox(value: item.checked, onChanged: canWrite ? (_) => _toggle(list, item) : null),
      onTap: canWrite ? () => _toggle(list, item) : null,
      title: Text(beautifyName(item.name), style: style),
      subtitle: recipes.isEmpty ? null : Text(s.shopping_from_recipes(recipes.join(', ')), style: theme.textTheme.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: canWrite ? () => _edit(list, item) : null,
            child: Text(formatShoppingQuantity(item.quantity, item.unit, LocaleMgr.getLocale(context)), style: style),
          ),
          // remove the item (not just check it); swiping left still works
          if (canWrite)
            IconButton(
              tooltip: s.shopping_remove_item,
              visualDensity: VisualDensity.compact,
              icon: FaIcon(FontAwesomeIcons.trashCan, size: 16, color: textStyle.color!.withValues(alpha: .6)),
              onPressed: () => _delete(list, item),
            ),
        ],
      ),
    );

    if (!canWrite) return tile;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: theme.colorScheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: FaIcon(FontAwesomeIcons.trashCan, color: theme.colorScheme.onError),
      ),
      onDismissed: (_) => _delete(list, item),
      child: GestureDetector(onLongPress: () => _edit(list, item), child: tile),
    );
  }
}

/// Name, quantity, unit (free text on lists) and aisle of an item.
class _ItemEditDialog extends StatefulWidget {
  final ShoppingItem item;
  final List<String> aisles;

  const _ItemEditDialog({required this.item, required this.aisles});

  @override
  State<_ItemEditDialog> createState() => _ItemEditDialogState();
}

class _ItemEditDialogState extends State<_ItemEditDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.item.name);
  late final TextEditingController _quantity = TextEditingController(
    text: widget.item.quantity == null ? '' : formatShoppingQuantity(widget.item.quantity, 'none', 'en'),
  );
  late final TextEditingController _unit = TextEditingController(text: widget.item.unit == 'none' ? '' : widget.item.unit);
  late String _aisle = widget.item.aisle;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final List<String> aisles = [...widget.aisles, if (!widget.aisles.contains(_aisle) && _aisle.isNotEmpty) _aisle];

    return AlertDialog(
      title: Text(s.shopping_edit_item),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MyTextField(label: s.shopping_item_name, textEditingController: _name),
          Row(
            children: [
              Expanded(
                child: MyTextField(
                  label: s.ingredient_quantity,
                  textEditingController: _quantity,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              Expanded(child: MyTextField(label: s.ingredient_unit, textEditingController: _unit)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: DropdownButtonFormField<String>(
            initialValue: aisles.contains(_aisle) ? _aisle : null,
              isExpanded: true,
              dropdownColor: theme.cardColor,
              decoration: myInputDecoration(context, label: s.shopping_aisle),
              items: aisles.map((a) => DropdownMenuItem(value: a, child: Text(a, style: textStyle))).toList(),
              onChanged: (a) => setState(() => _aisle = a ?? _aisle),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(style: neutralTextButtonStyle(context), onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(
          onPressed: () {
            final String name = _name.text.trim();
            if (name.isEmpty) return;
            final double? q = double.tryParse(_quantity.text.trim().replaceAll(',', '.'));
            Navigator.pop(
              context,
              widget.item.copy()
                ..name = name
                ..quantity = q == 0 ? null : q
                ..unit = _unit.text.trim().isEmpty ? 'none' : _unit.text.trim()
                ..aisle = _aisle,
            );
          },
          child: Text(s.common_save),
        ),
      ],
    );
  }
}
