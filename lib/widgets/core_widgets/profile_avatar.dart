import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';
import '../../pages/settings/general_settings_page.dart';
import '../../themes/colors.dart';
import '../../utilities/string_functions.dart';

/// User initials with the connection dot (green online, red offline).
class ProfileAvatar extends StatelessWidget {
  final double radius;

  const ProfileAvatar({super.key, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DatabaseMgr(),
      builder: (context, _) {
        final String name = DatabaseMgr().localMgr.getUser()?.name ?? '';
        return SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: radius,
                child: Text(name.isEmpty ? '?' : getInitials(name), style: TextStyle(fontSize: radius * .75)),
              ),
              Positioned(
                top: -1,
                right: -1,
                child: Container(
                  width: radius * .6,
                  height: radius * .6,
                  decoration: BoxDecoration(
                    color: DatabaseMgr().isOnline ? StatusColors.success : StatusColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).cardColor, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// App bar leading button of every main tab: opens the settings (account,
/// privacy, sign out). Same place on all tabs.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: S.of(context).settings,
      icon: const ProfileAvatar(),
      onPressed: () => Navigator.of(context).pushNamed(GeneralSettingsPage.route),
    );
  }
}
