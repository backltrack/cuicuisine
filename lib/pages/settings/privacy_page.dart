import 'package:flutter/material.dart';

import '../../database/database_mgr.dart';
import '../../generated/l10n.dart';

/// Privacy policy (GDPR article 13). The controller contact comes from the
/// server configuration (/privacy), so it is never hardcoded in the app.
class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  late final Future<String?> _contact = DatabaseMgr().remoteMgr.getPrivacyContact();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);

    Widget section(String title, Widget body) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.displayMedium),
          const SizedBox(height: 6),
          body,
        ],
      ),
    );
    Widget text(String value) => Text(value, style: theme.textTheme.bodyLarge);

    return Scaffold(
      appBar: AppBar(title: Text(s.privacy_title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Padding(padding: const EdgeInsets.only(bottom: 20), child: text(s.privacy_intro)),
          section(
            s.privacy_controller_title,
            FutureBuilder<String?>(
              future: _contact,
              builder: (context, snapshot) => SelectableText(
                s.privacy_controller(snapshot.data ?? s.privacy_contact_unavailable),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          section(s.privacy_data_title, text(s.privacy_data)),
          section(s.privacy_purpose_title, text(s.privacy_purpose)),
          section(s.privacy_recipients_title, text(s.privacy_recipients)),
          section(s.privacy_retention_title, text(s.privacy_retention)),
          section(s.privacy_rights_title, text(s.privacy_rights)),
          section(s.privacy_security_title, text(s.privacy_security)),
          Text(s.privacy_updated, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
