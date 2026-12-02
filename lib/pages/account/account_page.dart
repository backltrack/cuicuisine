import 'dart:io';

import 'package:cuicuisine/models/data_model.dart';
import 'package:cuicuisine/pages/account/update_password.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../database/database_mgr.dart';
import '../../themes/theme_mgr.dart';

import '../../generated/l10n.dart';
import '../../utilities/string_functions.dart';
import '../../utilities/toast_notifier.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../../widgets/core_widgets/my_text_field.dart';
import 'remove_account.dart';
import '../settings/privacy_page.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class AccountPage extends StatefulWidget {
  static const String route = '/account';

  const AccountPage({ super.key });

  @override
  _AccountPageState createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  AppUser? user = DatabaseMgr().localMgr.getUser();
  bool _exporting = false;

  Future<void> _editName(BuildContext context) async {
    final TextEditingController nameEditingController = TextEditingController(text: user!.name);

    final bool? confirmed = await showAlertDialog(
      action: S.of(context).common_save,
      context: context,
      title: S.of(context).account_edit_name,
      description: MyTextField(
        autofocus: true,
        textEditingController: nameEditingController,
        label: S.of(context).account_name_label,
        icon: FontAwesomeIcons.idCard,
        textCapitalization: TextCapitalization.words,
      ),
    );

    if (confirmed == null) return;
    if (!confirmed) return;

    final String newName = nameEditingController.text.trim();
    if (newName.isEmpty || newName == user!.name) return;

    await DatabaseMgr().localMgr.updateUser(name: newName);

    if (!context.mounted) return;
    setState(() {
      user = DatabaseMgr().localMgr.getUser();
    });
  }

  /// Zip with donnees.json and the recipe pictures, saved where the user chooses.
  /// Desktop: the "save as" dialog first (where to save), then the download
  /// and the file is written. Mobile / web: the download first, the system
  /// then saves the bytes (it needs them to open its dialog).
  Future<void> _exportData() async {
    final s = S.of(context);
    if (_exporting) return;
    final bool desktop = !kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS);
    final String fileName = 'cuicuisine-${DateTime.now().toIso8601String().substring(0, 10)}.zip';
    try {
      String? path;
      if (desktop) {
        path = await FilePicker.platform.saveFile(dialogTitle: s.account_export, fileName: fileName);
        if (path == null) return; // cancelled
      }
      setState(() => _exporting = true);
      final List<int>? bytes = await DatabaseMgr().remoteMgr.exportMyData();
      if (bytes == null) {
        ToastNotifier().showError(s.account_export_failed);
        return;
      }
      if (desktop) {
        await File(path!).writeAsBytes(bytes, flush: true);
      } else {
        path = await FilePicker.platform.saveFile(dialogTitle: s.account_export, fileName: fileName, bytes: Uint8List.fromList(bytes));
        if (path == null && !kIsWeb) return; // cancelled
      }
      ToastNotifier().showSuccess(path == null ? s.account_export_done : '${s.account_export_done} : $path');
    } catch (e) {
      ToastNotifier().showError(s.account_export_failed);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).account),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.all(48),
              child: CircleAvatar(
                radius: 64,
                backgroundColor: ThemeMgr.getTheme(context)!.primaryColor,
                child: Text(getInitials(DatabaseMgr().localMgr.getUserName()), style: ThemeMgr.getTheme(context)!.textTheme.displayLarge),
              ),
            )
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                title: Text(user!.email, style: ThemeMgr.getTheme(context)!.textTheme.displayMedium),
              ),
              ListTile(
                title: Text(user!.name, style: ThemeMgr.getTheme(context)!.textTheme.displayMedium),
                trailing: IconButton(
                  onPressed: () => _editName(context),
                  icon: const FaIcon(FontAwesomeIcons.pen)
                )
              ),
              ListTile(
                title: Text("************", style: ThemeMgr.getTheme(context)!.textTheme.displayMedium),
                trailing: IconButton(
                  onPressed: DatabaseMgr().isOnline && DatabaseMgr().isCompatible ? () {
                    Navigator.pushNamed(context, UpdatePassword.route);
                  } : () {
                    ToastNotifier().showWarning(DatabaseMgr().isCompatible ? S.of(context).connexion_needed2 : S.of(context).outdated_version_login_blocked);
                  },
                  icon: const FaIcon(FontAwesomeIcons.pen)
                )
              )
            ]
          ),
          

          const Spacer(),
          const Divider(),
          // GDPR: access / portability
          ListTile(
            title: Text(S.of(context).account_export),
            leading: const FaIcon(FontAwesomeIcons.fileExport),
            // the zip of all the pictures can take a while
            subtitle: _exporting ? Text(S.of(context).account_export_in_progress) : null,
            trailing: _exporting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
            onTap: _exporting ? null : _exportData,
          ),
          ListTile(
            title: Text(S.of(context).privacy_title),
            leading: const FaIcon(FontAwesomeIcons.shieldHalved),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPage())),
          ),
          const Divider(),
          // remove account
          ListTile(
              title: Text(S.of(context).remove_account),
              leading: const FaIcon(FontAwesomeIcons.userSlash),
              onTap: DatabaseMgr().isOnline && DatabaseMgr().isCompatible ? () {
                Navigator.pushNamed(context, RemoveAccountPage.route);
              } : () {
                ToastNotifier().showWarning(DatabaseMgr().isCompatible ? S.of(context).connexion_needed2 : S.of(context).outdated_version_login_blocked);
              }
          )
        ]
      )
    );
  }
}