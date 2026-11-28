import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../models/shopping_model.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import 'shopping_list_page.dart';
import 'shopping_list_share_page.dart';

/// "My lists" (personal list first) and "Shared with me".
class ShoppingListsPage extends StatefulWidget {
  const ShoppingListsPage({super.key});

  @override
  State<ShoppingListsPage> createState() => _ShoppingListsPageState();
}

class _ShoppingListsPageState extends State<ShoppingListsPage> {
  @override
  void initState() {
    super.initState();
    // creates the personal list server side on first use, fetches shared lists
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    await DatabaseMgr().synchronization.sync();
  }

  Future<String?> _askName(BuildContext context, {String initial = ''}) {
    final controller = TextEditingController(text: initial);
    final s = S.of(context);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.shopping_list_name),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: Theme.of(context).textTheme.bodyLarge,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(s.shopping_save),
          ),
        ],
      ),
    );
  }

  Future<void> _create() async {
    final String? name = await _askName(context);
    if (name == null || name.isEmpty) return;
    await DatabaseMgr().localMgr.addShoppingList(name);
  }

  Future<void> _onMenu(ShoppingList list, String action) async {
    final s = S.of(context);
    switch (action) {
      case 'rename':
        final String? name = await _askName(context, initial: list.name);
        if (name != null && name.isNotEmpty) {
          await DatabaseMgr().localMgr.renameShoppingList(list.id, name);
        }
      case 'delete':
        final bool? ok = await showAlertDialog(
          context: context,
          title: s.shopping_delete_list,
          action: s.remove_button,
          description: Text(s.shopping_delete_list_confirm(list.name), textAlign: TextAlign.center),
        );
        if (ok == true) await DatabaseMgr().localMgr.deleteShoppingList(list.id);
      case 'share':
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ShoppingListSharePage(listId: list.id)),
        );
      case 'leave':
        final bool? ok = await showAlertDialog(
          context: context,
          title: s.shopping_leave,
          action: s.shopping_leave,
          description: Text(s.shopping_leave_confirm(list.name), textAlign: TextAlign.center),
        );
        if (ok == true && !await DatabaseMgr().remoteMgr.leaveShoppingList(list.id)) {
          ToastNotifier().showError(s.connexion_needed2);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final String? userId = DatabaseMgr().localMgr.getUserId();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.shopping_title),
        actions: [
          IconButton(
            tooltip: s.shopping_join,
            icon: const Icon(Icons.group_add),
            onPressed: () => showJoinShoppingListDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(s.shopping_new_list),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ValueListenableBuilder<Box<ShoppingList>>(
          valueListenable: DatabaseMgr().localMgr.shoppingListsListenable(),
          builder: (context, _, _) {
            final all = DatabaseMgr().localMgr.getShoppingLists();
            final mine = all.where((l) => l.ownerId == userId).toList()
              ..sort((a, b) {
                if (a.personal != b.personal) return a.personal ? -1 : 1;
                return a.name.toLowerCase().compareTo(b.name.toLowerCase());
              });
            final shared = all.where((l) => l.ownerId != userId).toList()
              ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

            return ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                _header(context, s.shopping_my_lists),
                if (mine.isEmpty)
                  ListTile(title: Text(s.shopping_no_list_offline)),
                ...mine.map((l) => _tile(context, l, isOwner: true)),
                if (shared.isNotEmpty) ...[
                  _header(context, s.shopping_shared_with_me),
                  ...shared.map((l) => _tile(context, l, isOwner: false)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _tile(BuildContext context, ShoppingList list, {required bool isOwner}) {
    final s = S.of(context);
    final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
    return ListTile(
      leading: Icon(list.personal ? Icons.person : (list.users.length > 1 ? Icons.group : Icons.list_alt)),
      title: Text(shoppingListDisplayName(context, list), style: textStyle),
      subtitle: Text(s.shopping_items_count(list.remainingCount)),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ShoppingListPage(listId: list.id)),
      ),
      trailing: list.personal
          ? null
          : PopupMenuButton<String>(
              onSelected: (a) => _onMenu(list, a),
              itemBuilder: (_) => [
                PopupMenuItem(value: 'share', child: Text(s.shopping_share, style: textStyle)),
                if (isOwner) ...[
                  PopupMenuItem(value: 'rename', child: Text(s.shopping_rename, style: textStyle)),
                  PopupMenuItem(value: 'delete', child: Text(s.shopping_delete_list, style: textStyle)),
                ] else
                  PopupMenuItem(value: 'leave', child: Text(s.shopping_leave, style: textStyle)),
              ],
            ),
    );
  }
}
