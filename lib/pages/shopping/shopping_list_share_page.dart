import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../widgets/core_widgets/shared_document_share_page.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import 'shopping_list_page.dart';

String shoppingListShareLink(String listId) => "cuicuisine://shopping/$listId";

/// Share page of a shopping list. Pops with true when the user left the list.
class ShoppingListSharePage extends StatelessWidget {
  final String listId;

  const ShoppingListSharePage({super.key, required this.listId});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final list = DatabaseMgr().localMgr.getShoppingList(listId);
    if (list == null) return Scaffold(appBar: AppBar());
    final String name = shoppingListDisplayName(context, list);

    return SharedDocumentSharePage(
      title: s.shopping_share,
      description: s.shopping_share_description,
      documentId: list.id,
      link: shoppingListShareLink(list.id),
      shareSubject: name,
      ownerId: list.ownerId,
      users: () => DatabaseMgr().localMgr.getShoppingList(listId)?.users ?? [],
      loadNames: () => DatabaseMgr().remoteMgr.getShoppingListUserNames(listId),
      removeUser: (userId) => DatabaseMgr().remoteMgr.removeUserFromShoppingList(listId, userId),
      leave: () => DatabaseMgr().remoteMgr.leaveShoppingList(listId),
      leaveLabel: s.shopping_leave,
      leaveConfirm: s.shopping_leave_confirm(name),
    );
  }
}

/// Opens the list if already a member, otherwise asks for confirmation and joins it.
Future<void> joinShoppingListById(BuildContext context, String id) async {
  final s = S.of(context);
  final navigator = Navigator.of(context);
  await joinSharedDocument(
    context: context,
    isMember: DatabaseMgr().localMgr.getShoppingList(id) != null,
    title: s.shopping_join,
    confirm: s.shopping_join_confirm,
    failed: s.shopping_join_failed,
    join: () async => (await DatabaseMgr().remoteMgr.joinShoppingList(id))?.name,
    joinedMessage: s.shopping_joined,
    open: () => navigator.push(MaterialPageRoute(builder: (_) => ShoppingListPage(listId: id))),
  );
}

/// Paste a share link or code to join a list (desktop, or link received by another way).
Future<void> showJoinShoppingListDialog(BuildContext context) async {
  final s = S.of(context);
  final String? id = await askSharedDocumentId(
    context,
    title: s.shopping_join,
    hint: s.shopping_join_hint,
    failed: s.shopping_join_failed,
  );
  if (id != null && context.mounted) await joinShoppingListById(context, id);
}
