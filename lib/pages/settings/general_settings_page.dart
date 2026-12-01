import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../database/database_mgr.dart';
import '../../l10n/locale_mgr.dart';
import '../../themes/theme_mgr.dart';
import '../../generated/l10n.dart';
import '../../themes/themes.dart';
import '../../widgets/core_widgets/alert_dialog.dart';
import '../account/account_page.dart';
import '../authentication/authentication_page.dart';
import 'credits_page.dart';
import 'privacy_page.dart';
import '../../widgets/core_widgets/profile_avatar.dart';
import 'cellar_page.dart';

class GeneralSettingsPage extends StatefulWidget {
  static const String route = "/settings";

  const GeneralSettingsPage({super.key});

  @override
  _GeneralSettingsPageState createState() => _GeneralSettingsPageState();
}

class _GeneralSettingsPageState extends State<GeneralSettingsPage> {
  bool wakelockState = false;

  @override
  void initState() {
    super.initState();

    wakelockState = DatabaseMgr().localMgr.loadWakelock() ?? false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).settings)),
      body: Column(
        children: [
          // Profile and connection state (moved from the drawer header)
          ListenableBuilder(
            listenable: DatabaseMgr(),
            builder: (context, _) {
              final user = DatabaseMgr().localMgr.getUser();
              return ListTile(
                leading: const ProfileAvatar(radius: 22),
                title: Text(user?.name ?? '', style: ThemeMgr.getTheme(context)!.textTheme.displayMedium),
                subtitle: Text(
                  '${user?.email ?? ''}\n${DatabaseMgr().isOnline ? S.of(context).profile_online : S.of(context).profile_offline}',
                ),
                isThreeLine: true,
                onTap: () => Navigator.pushNamed(context, AccountPage.route),
              );
            },
          ),
          const Divider(),
          // Theme
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(
                  S.of(context).general_settings_theme,
                  style: ThemeMgr.getTheme(context)!.textTheme.displayMedium,
                ),
                const Spacer(),
                PopupMenuButton(
                  icon: const FaIcon(FontAwesomeIcons.palette),
                  itemBuilder: (context) => List<PopupMenuItem>.generate(
                    AppThemes.themes.length,
                    (index) => PopupMenuItem(
                      child: Text(
                        AppThemes.themes[index],
                        style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge,
                      ),
                      onTap: () {
                        setState(() {
                          ThemeMgr.setTheme(context, index);
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Language
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(
                  S.of(context).general_settings_language,
                  style: ThemeMgr.getTheme(context)!.textTheme.displayMedium,
                ),
                const Spacer(),
                PopupMenuButton(
                  icon: const FaIcon(FontAwesomeIcons.language),
                  itemBuilder: (context) => List<PopupMenuItem>.generate(
                    S.delegate.supportedLocales.length,
                    (index) => PopupMenuItem(
                      child: Text(
                        S.delegate.supportedLocales[index].languageCode,
                        style: ThemeMgr.getTheme(context)!.textTheme.bodyLarge,
                      ),
                      onTap: () {
                        LocaleMgr.setLocale(
                          context,
                          S.delegate.supportedLocales[index].languageCode,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Keep Screen Awake
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(
                  S.of(context).general_settings_awake,
                  style: ThemeMgr.getTheme(context)!.textTheme.displayMedium,
                ),
                const Spacer(),
                Switch(
                  value: wakelockState,
                  onChanged: (bool val) {
                    setState(() {
                      wakelockState = val;
                    });
                    DatabaseMgr().localMgr.saveWakelock(wakelockState);
                    wakelockState
                        ? WakelockPlus.enable()
                        : WakelockPlus.disable();
                  },
                ),
              ],
            ),
          ),

          // const Divider(),
          // // Synchronization
          // ListTile(
          //   title: Text(S.of(context).general_settings_synchronization, style: ThemeMgr.getTheme(context)!.textTheme.displayMedium),
          //   trailing: const FaIcon(FontAwesomeIcons.arrowsRotate),
          //   onTap: () {
          //     Navigator.pushNamed(context, SynchronizationStatusPage.route);
          //   }
          // ),
          const Spacer(),
          const Divider(),
          // Wine cellar (read-only copy of PLOC)
          ListTile(
            title: Text(S.of(context).cellar_title),
            leading: const FaIcon(FontAwesomeIcons.wineBottle),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CellarPage())),
          ),
          // Privacy (GDPR information)
          ListTile(
            title: Text(S.of(context).privacy_title),
            leading: const FaIcon(FontAwesomeIcons.shieldHalved),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPage())),
          ),
          // Credits
          ListTile(
            title: Text(S.of(context).general_settings_credits),
            leading: const FaIcon(FontAwesomeIcons.circleInfo),
            onTap: () {
              Navigator.pushNamed(context, CreditsPage.route);
            },
          ),
          const Divider(),
          // remove account
          ListTile(
            title: Text(S.of(context).account),
            leading: const FaIcon(FontAwesomeIcons.user),
            onTap: () {
              Navigator.pushNamed(context, AccountPage.route);
            },
          ),
          const Divider(),
          // Sign out
          ListTile(
            title: Text(S.of(context).general_settings_signout),
            leading: const FaIcon(FontAwesomeIcons.rightFromBracket),
            onTap: () async {
              bool? shouldSignOut = await showAlertDialog(
                destructive: true,
                context: context,
                title: S.of(context).sign_out_popup_title,
                action: S.of(context).sign_out_popup_title,
                description: Text(S.of(context).sign_out_popup_description),
              );
              if (shouldSignOut != null && shouldSignOut) {
                await DatabaseMgr().localMgr.deleteCredentials();
                await DatabaseMgr().localMgr.clearAllUserData();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  LogInPage.route,
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
