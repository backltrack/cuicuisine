import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../utilities/app_version.dart';

/// Opens the download of the latest APK published by the server.
Future<void> downloadAppUpdate() async {
  final String? serverUri = DatabaseMgr().localMgr.getServerUri();
  if (serverUri == null) return;
  await launchUrl(
    Uri.parse("$serverUri/apk/download"),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
}

/// "A new version is available" (Android): download, or hide it until the
/// next launch.
class UpdateBanner extends StatefulWidget {
  const UpdateBanner({super.key});

  /// Hidden by "Later" for this session.
  static bool _dismissed = false;

  /// Shown when a newer APK is published and the app can install it.
  static bool get visible =>
      !_dismissed && AppVersion.canDownloadUpdate && DatabaseMgr().isCompatible && DatabaseMgr().updateAvailable;

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  @override
  Widget build(BuildContext context) {
    if (UpdateBanner._dismissed) return const SizedBox.shrink();
    final s = S.of(context);
    final theme = Theme.of(context);
    return MaterialBanner(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      backgroundColor: theme.cardColor,
      leading: const FaIcon(FontAwesomeIcons.circleArrowUp, size: 20),
      content: Text(s.app_update_banner(DatabaseMgr().latestApp?.label ?? '')),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: theme.textTheme.bodyLarge?.color),
          onPressed: () => setState(() => UpdateBanner._dismissed = true),
          child: Text(s.app_update_later),
        ),
        ElevatedButton.icon(
          onPressed: downloadAppUpdate,
          icon: const FaIcon(FontAwesomeIcons.download, size: 14),
          label: Text(s.outdated_version_download),
        ),
      ],
    );
  }
}
