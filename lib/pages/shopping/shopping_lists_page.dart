import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../models/shopping_model.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import 'shopping_list_page.dart';
import 'shopping_list_share_page.dart';
import '../../widgets/core_widgets/icon_menu_item.dart';
import '../../widgets/core_widgets/empty_state.dart';
import '../common/name_entry_page.dart';
import '../../widgets/core_widgets/profile_avatar.dart';
import '../../widgets/core_widgets/action_sheet.dart';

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
    final s = S.of(context);
    return askName(
      context,
      title: initial.isEmpty ? s.shopping_new_list : s.shopping_rename,
      label: s.shopping_list_name,
      buttonLabel: s.common_save,
      icon: FontAwesomeIcons.listUl,
      initialName: initial,
    );
  }

  /// "+": create a list or join a shared one.
  Future<void> _onAdd() async {
    final s = S.of(context);
    final String? choice = await showActionSheet<String>(context, actions: [
      SheetAction('new', FontAwesomeIcons.plus, s.shopping_new_list),
      SheetAction('join', FontAwesomeIcons.link, s.shopping_join),
    ]);
    if (!mounted) return;
    if (choice == 'new') {
      await _create();
    } else if (choice == 'join') {
      await showJoinShoppingListDialog(context);
    }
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
          destructive: true,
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
          destructive: true,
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
        leading: const ProfileAvatarButton(),
        title: Text(s.shopping_title),
      ),
      floatingActionButton: FloatingActionButton(
        // unique tag: the tabs live in the same route (Hero tags must differ)
        heroTag: 'fab_shopping_lists',
        tooltip: s.shopping_new_list,
        onPressed: _onAdd,
        child: const FaIcon(FontAwesomeIcons.plus),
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
                  EmptyState(message: s.shopping_no_list_offline, icon: FontAwesomeIcons.cartShopping),
                ...mine.map((l) => _tile(context, l, isOwner: true)),
                if (shared.isNotEmpty) ...[
                  _header(context, s.common_shared_with_me),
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
    child: Text(title, style: Theme.of(context).textTheme.displayMedium),
  );

  Widget _tile(BuildContext context, ShoppingList list, {required bool isOwner}) {
    final s = S.of(context);
    final TextStyle textStyle = Theme.of(context).textTheme.bodyLarge!;
    return ListTile(
      leading: Icon(list.personal ? FontAwesomeIcons.user : (list.users.length > 1 ? FontAwesomeIcons.userGroup : FontAwesomeIcons.listUl)),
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
                iconMenuItem(context, value: 'share', label: s.shopping_share, icon: FontAwesomeIcons.share),
                if (isOwner) ...[
                  iconMenuItem(context, value: 'rename', label: s.shopping_rename, icon: FontAwesomeIcons.penToSquare),
                  iconMenuItem(context, value: 'delete', label: s.shopping_delete_list, icon: FontAwesomeIcons.trashCan),
                ] else
                  iconMenuItem(context, value: 'leave', label: s.shopping_leave, icon: FontAwesomeIcons.rightFromBracket),
              ],
            ),
    );
  }
}
