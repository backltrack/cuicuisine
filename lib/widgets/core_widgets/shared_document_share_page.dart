import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../utilities/toast_notifier.dart';
import 'alert_dialog.dart';

/// Extracts a document id (24 hex chars) from a share link or a raw code.
String? sharedDocumentIdFromText(String text) => RegExp(r'[a-fA-F0-9]{24}').firstMatch(text)?.group(0);

/// Share page of a document with members (shopping list, meal plan): link,
/// QR code, members; the owner removes members, the others can leave.
/// Pops with true when the user left the document.
class SharedDocumentSharePage extends StatefulWidget {
  final String title;
  final String description;
  final String documentId;
  final String link;
  final String shareSubject;
  final String ownerId;
  /// read on each build: members change when someone is removed
  final List<String> Function() users;
  final Future<Map<String, String>> Function() loadNames;
  final Future<bool> Function(String userId) removeUser;
  final Future<bool> Function() leave;
  final String leaveLabel;
  final String leaveConfirm;

  const SharedDocumentSharePage({
    super.key,
    required this.title,
    required this.description,
    required this.documentId,
    required this.link,
    required this.shareSubject,
    required this.ownerId,
    required this.users,
    required this.loadNames,
    required this.removeUser,
    required this.leave,
    required this.leaveLabel,
    required this.leaveConfirm,
  });

  @override
  State<SharedDocumentSharePage> createState() => _SharedDocumentSharePageState();
}

class _SharedDocumentSharePageState extends State<SharedDocumentSharePage> {
  Map<String, String>? _names;

  @override
  void initState() {
    super.initState();
    _loadNames();
  }

  Future<void> _loadNames() async {
    final names = await widget.loadNames();
    if (mounted) setState(() => _names = names);
  }

  Future<void> _remove(String userId) async {
    final s = S.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: s.remove_button,
      action: s.remove_button,
      description: Text(s.shopping_remove_member(_names?[userId] ?? userId), textAlign: TextAlign.center),
    );
    if (ok != true) return;
    if (await widget.removeUser(userId)) {
      await _loadNames();
    } else {
      ToastNotifier().showError(s.connexion_needed2);
    }
  }

  Future<void> _leave() async {
    final s = S.of(context);
    final navigator = Navigator.of(context);
    final bool? ok = await showAlertDialog(
      context: context,
      title: widget.leaveLabel,
      action: widget.leaveLabel,
      description: Text(widget.leaveConfirm, textAlign: TextAlign.center),
    );
    if (ok != true) return;
    if (await widget.leave()) {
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
    final String? me = DatabaseMgr().localMgr.getUserId();
    final bool isOwner = widget.ownerId == me;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(widget.description, style: theme.textTheme.bodyMedium),
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: Text(s.shopping_share_link, style: textStyle),
            onTap: () => Share.share(widget.link, subject: widget.shareSubject),
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(8),
              child: QrImageView(data: widget.link, version: QrVersions.auto, size: 200),
            ),
          ),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: theme.colorScheme.onSurface),
              onPressed: () => Clipboard.setData(ClipboardData(text: widget.documentId)),
              child: Text(widget.documentId),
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
            ...widget.users().map((userId) {
              final List<String> tags = [
                if (userId == widget.ownerId) s.shopping_owner,
                if (userId == me) s.shopping_you,
              ];
              return ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(_names![userId] ?? '…', style: textStyle),
                subtitle: tags.isEmpty ? null : Text(tags.join(', ')),
                trailing: isOwner && userId != me
                    ? IconButton(icon: const Icon(Icons.person_remove_outlined), onPressed: () => _remove(userId))
                    : null,
              );
            }),
          if (!isOwner)
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                icon: const Icon(Icons.logout),
                label: Text(widget.leaveLabel),
                onPressed: _leave,
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens the document if already a member, otherwise confirms and joins it.
Future<void> joinSharedDocument({
  required BuildContext context,
  required bool isMember,
  required String title,
  required String confirm,
  required String failed,
  required Future<String?> Function() join, // returns the joined document name
  required String Function(String name) joinedMessage,
  required void Function() open,
}) async {
  final s = S.of(context);
  if (isMember) {
    open();
    return;
  }
  final bool? ok = await showAlertDialog(
    context: context,
    title: title,
    action: s.join_button,
    description: Text(confirm, textAlign: TextAlign.center),
  );
  if (ok != true) return;
  final String? name = await join();
  if (name == null) {
    ToastNotifier().showError(failed);
    return;
  }
  ToastNotifier().showSuccess(joinedMessage(name));
  open();
}

/// Paste a share link or code; returns the document id.
Future<String?> askSharedDocumentId(BuildContext context, {required String title, required String hint, required String failed}) async {
  final s = S.of(context);
  final controller = TextEditingController();
  final ClipboardData? clip = await Clipboard.getData(Clipboard.kTextPlain);
  final String? fromClipboard = sharedDocumentIdFromText(clip?.text ?? '');
  if (fromClipboard != null) controller.text = fromClipboard;
  if (!context.mounted) return null;

  final String? text = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
        ElevatedButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(s.join_button)),
      ],
    ),
  );
  final String? id = sharedDocumentIdFromText(text ?? '');
  if (id == null && text != null && text.trim().isNotEmpty) ToastNotifier().showError(failed);
  return id;
}
