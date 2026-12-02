import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Version of the app (pubspec "x.y.z") and build number (build date
/// yymmddHH, set by scripts/build.sh).
class AppVersion {
  /// empty: unknown (APK published before versioned names)
  final String version;
  final int build;

  const AppVersion(this.version, this.build);

  /// This app, loaded at startup.
  static AppVersion? current;

  static Future<void> load() async {
    final info = await PackageInfo.fromPlatform();
    current = AppVersion(info.version, int.tryParse(info.buildNumber) ?? 0);
  }

  /// Only the Android APK can be updated from the app (the web app is served
  /// up to date by the server, Linux is built locally).
  static bool get canDownloadUpdate => !kIsWeb && Platform.isAndroid;

  static List<int> _parse(String v) => v.split('.').map((s) => int.tryParse(s) ?? 0).toList();

  /// [a] >= [b] for "x.y.z" versions.
  static bool semverGte(String a, String b) {
    final pa = _parse(a), pb = _parse(b);
    for (int i = 0; i < 3; i++) {
      final int x = i < pa.length ? pa[i] : 0, y = i < pb.length ? pb[i] : 0;
      if (x != y) return x > y;
    }
    return true;
  }

  /// Newer version, or same version and newer build. Unknown version: the
  /// build numbers (dates) decide.
  bool isNewerThan(AppVersion other) {
    if (version.isNotEmpty && other.version.isNotEmpty && version != other.version) {
      return semverGte(version, other.version);
    }
    return build > other.build;
  }

  /// "1.2.0 (26120221)"
  String get label => [if (version.isNotEmpty) version, if (build > 1) '($build)'].join(' ');
}
