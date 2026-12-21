import 'dart:io';

/// Data folder of the Linux app (Hive boxes, pictures), named after the app id.
/// The app id was com.example.cuicuisine: its folder is moved once to the new
/// name on the first launch, so nothing is lost.
class LinuxDataDir {
  LinuxDataDir._();

  static const String _appId = 'com.backltrack.cuicuisine';
  static const String _oldAppId = 'com.example.cuicuisine';

  static String? _path;

  /// "~/.local/share/com.backltrack.cuicuisine" (without trailing slash).
  static String get path => _path ??= _resolve();

  static String _resolve() {
    final String base = '${Platform.environment['HOME']}/.local/share';
    final String current = '$base/$_appId';
    final Directory old = Directory('$base/$_oldAppId');
    if (!Directory(current).existsSync() && old.existsSync()) {
      try {
        old.renameSync(current);
      } on FileSystemException {
        return old.path; // could not move it: keep using it
      }
    }
    return current;
  }
}
