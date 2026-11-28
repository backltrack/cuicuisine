import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../l10n/locale_mgr.dart';
import '../../models/default_aisles.dart';
import '../../utilities/aisle_resolver.dart';
import '../../widgets/core_widgets/alert_dialog.dart';

/// The user's aisles: order (store layout), rename, add, delete. Synced with the profile.
class ShoppingAislesPage extends StatefulWidget {
  const ShoppingAislesPage({super.key});

  @override
  State<ShoppingAislesPage> createState() => _ShoppingAislesPageState();
}

class _ShoppingAislesPageState extends State<ShoppingAislesPage> {
  List<String>? _aisles;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aisles ??= [...AisleResolver.current(LocaleMgr.getLocale(context)).aisles];
  }

  Future<void> _save(List<String> aisles, {Map<String, String>? renamed}) async {
    setState(() => _aisles = aisles);
    final user = DatabaseMgr().localMgr.getUser();
    Map<String, String>? ingredientAisles;
    if (renamed != null && user?.ingredientAisles != null) {
      // ingredients classified in a renamed aisle follow it
      ingredientAisles = user!.ingredientAisles!.map((k, v) => MapEntry(k, renamed[v] ?? v));
    }
    await DatabaseMgr().localMgr.updateUser(aisles: aisles, ingredientAisles: ingredientAisles);
  }

  Future<String?> _askName({String initial = ''}) {
    final controller = TextEditingController(text: initial);
    final s = S.of(context);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.shopping_aisle_name),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: Theme.of(context).textTheme.bodyLarge,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: Text(s.shopping_save)),
        ],
      ),
    );
  }

  Future<void> _add() async {
    final String? name = await _askName();
    if (name == null || name.isEmpty || _aisles!.contains(name)) return;
    await _save([..._aisles!, name]);
  }

  Future<void> _rename(int index) async {
    final String old = _aisles![index];
    final String? name = await _askName(initial: old);
    if (name == null || name.isEmpty || name == old || _aisles!.contains(name)) return;
    await _save([..._aisles!]..[index] = name, renamed: {old: name});
  }

  Future<void> _delete(int index) async {
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.remove_button,
      action: s.remove_button,
      description: Text(s.shopping_delete_aisle_confirm(_aisles![index]), textAlign: TextAlign.center),
    );
    if (ok == true) await _save([..._aisles!]..removeAt(index));
  }

  Future<void> _reset() async {
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.shopping_reset_aisles,
      description: Text(s.shopping_reset_aisles_confirm, textAlign: TextAlign.center),
    );
    if (ok == true && mounted) await _save(defaultAisleNames(LocaleMgr.getLocale(context)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
    final aisles = _aisles!;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.shopping_aisles_title),
        actions: [
          IconButton(tooltip: s.shopping_reset_aisles, icon: const Icon(Icons.restart_alt), onPressed: _reset),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text(s.shopping_add_aisle),
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: aisles.length,
        onReorder: (from, to) {
          final list = [...aisles];
          final String moved = list.removeAt(from);
          list.insert(to > from ? to - 1 : to, moved);
          _save(list);
        },
        itemBuilder: (context, i) => ListTile(
          key: ValueKey(aisles[i]),
          leading: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
          title: Text(aisles[i], style: textStyle),
          onTap: () => _rename(i),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(i)),
        ),
      ),
    );
  }
}
