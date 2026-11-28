import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../models/shopping_model.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/shopping_widgets/shopping_add_flow.dart';
import 'shopping_list_page.dart';

String shoppingListShareLink(String listId) => "cuicuisine://shopping/$listId";

/// Extracts a list id from a share link or a raw code.
String? shoppingListIdFromText(String text) =>
    RegExp(r'[a-fA-F0-9]{24}').firstMatch(text)?.group(0);

/// Share link / QR code, members, and leave (members) or remove members (owner).
class ShoppingListSharePage extends StatefulWidget {
  final String listId;

  const ShoppingListSharePage({super.key, required this.listId});

  @override
  State<ShoppingListSharePage> createState() => _ShoppingListSharePageState();
}

class _ShoppingListSharePageState extends State<ShoppingListSharePage> {
  Map<String, String>? _names;

  @override
  void initState() {
    super.initState();
    _loadNames();
  }

  Future<void> _loadNames() async {
    final names = await DatabaseMgr().remoteMgr.getShoppingListUserNames(widget.listId);
    if (mounted) setState(() => _names = names);
  }

  Future<void> _remove(ShoppingList list, String userId) async {
    final s = S.of(context);
    final String name = _names?[userId] ?? userId;
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.remove_button,
      action: s.remove_button,
      description: Text(s.shopping_remove_member(name), textAlign: TextAlign.center),
    );
    if (ok != true) return;
    if (await DatabaseMgr().remoteMgr.removeUserFromShoppingList(list.id, userId)) {
      await _loadNames();
    } else {
      ToastNotifier().showError(s.connexion_needed2);
    }
  }

  Future<void> _leave(ShoppingList list) async {
    final s = S.of(context);
    final navigator = Navigator.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.shopping_leave,
      action: s.shopping_leave,
      description: Text(s.shopping_leave_confirm(shoppingListDisplayName(context, list)), textAlign: TextAlign.center),
    );
    if (ok != true) return;
    if (await DatabaseMgr().remoteMgr.leaveShoppingList(list.id)) {
      // true = left: the list page closes too
      navigator.pop(true);
    } else {
      ToastNotifier().showError(s.connexion_needed2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final TextStyle textStyle = theme.textTheme.bodyLarge!;
    final ShoppingList? list = DatabaseMgr().localMgr.getShoppingList(widget.listId);
    final String? me = DatabaseMgr().localMgr.getUserId();
    if (list == null) return Scaffold(appBar: AppBar());

    final bool isOwner = list.ownerId == me;
    final String link = shoppingListShareLink(list.id);

    return Scaffold(
      appBar: AppBar(title: Text(s.shopping_share)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(s.shopping_share_description, style: theme.textTheme.bodyMedium),
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: Text(s.shopping_share_link, style: textStyle),
            onTap: () => Share.share(link, subject: shoppingListDisplayName(context, list)),
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: QrImageView(data: link, version: QrVersions.auto, size: 200),
            ),
          ),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.onSurface),
              onPressed: () => Clipboard.setData(ClipboardData(text: list.id)),
              child: Text(list.id),
            ),
          ),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(s.shopping_members, style: theme.textTheme.titleMedium),
          ),
          if (_names == null)
            const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
          else
            ...list.users.map((userId) {
              final List<String> tags = [
                if (userId == list.ownerId) s.shopping_owner,
                if (userId == me) s.shopping_you,
              ];
              return ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(_names![userId] ?? '…', style: textStyle),
                subtitle: tags.isEmpty ? null : Text(tags.join(', ')),
                trailing: isOwner && userId != me
                    ? IconButton(icon: const Icon(Icons.person_remove_outlined), onPressed: () => _remove(list, userId))
                    : null,
              );
            }),
          if (!isOwner)
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                icon: const Icon(Icons.logout),
                label: Text(s.shopping_leave),
                onPressed: () => _leave(list),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Joining ──────────────────────────────────────────────────────────

/// Opens the list if already a member, otherwise asks for confirmation and joins it.
Future<void> joinShoppingListById(BuildContext context, String id) async {
  final s = S.of(context);
  final navigator = Navigator.of(context);
  void open() => navigator.push(MaterialPageRoute(builder: (_) => ShoppingListPage(listId: id)));

  if (DatabaseMgr().localMgr.getShoppingList(id) != null) {
    open();
    return;
  }
  final bool? ok = await showAlertDialog(
    context: context,
    title: s.shopping_join,
    action: s.join_button,
    description: Text(s.shopping_join_confirm, textAlign: TextAlign.center),
  );
  if (ok != true) return;
  final ShoppingList? list = await DatabaseMgr().remoteMgr.joinShoppingList(id);
  if (list == null) {
    ToastNotifier().showError(s.shopping_join_failed);
    return;
  }
  ToastNotifier().showSuccess(s.shopping_joined(list.name));
  open();
}

/// Paste a share link or code to join a list (desktop, or link received by another way).
Future<void> showJoinShoppingListDialog(BuildContext context) async {
  final s = S.of(context);
  final controller = TextEditingController();
  final ClipboardData? clip = await Clipboard.getData(Clipboard.kTextPlain);
  final String? fromClipboard = shoppingListIdFromText(clip?.text ?? '');
  if (fromClipboard != null) controller.text = fromClipboard;
  if (!context.mounted) return;

  final String? text = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(s.shopping_join),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(hintText: s.shopping_join_hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(s.join_button)),
      ],
    ),
  );
  final String? id = shoppingListIdFromText(text ?? '');
  if (id == null || !context.mounted) {
    if (text != null && text.trim().isNotEmpty) ToastNotifier().showError(s.shopping_join_failed);
    return;
  }
  await joinShoppingListById(context, id);
}

