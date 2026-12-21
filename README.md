# Cuicuisine

A recipe book app, built with Flutter (targets Android, Linux desktop and Web).

## Getting started

1. Install a Flutter SDK matching `^3.9.2` (see `pubspec.yaml`).
2. Fetch dependencies:
   ```sh
   flutter pub get
   ```
3. Make sure `assets/keys/public_key.pem` exists (see [Encrypted credentials (RSAEncrypter)](#encrypted-credentials-rsaencrypter) below) — the app won't be able to log in/sign up without it.
4. Generate the code that is not committed (translations, then Hive adapters):
   ```sh
   dart run intl_utils:generate
   dart run build_runner build --delete-conflicting-outputs
   ```
5. Run the app:
   ```sh
   flutter run
   ```

If you change localization files, the Hive models, or want updated launcher icons, see the relevant sections below before running the app.

## Localization

Translations live in `lib/l10n/*.arb` (main locale: `fr`). The localization classes in `lib/generated/` are generated, not committed (`.gitignore`): generate them after cloning and after editing an `.arb` file (`scripts/build.sh` and `scripts/build-and-install-linux.sh` do it too):

```sh
dart run intl_utils:generate
```

This reads the `flutter_intl` section of `pubspec.yaml` and regenerates the `S` class and the per-locale message files used throughout the app (`S.of(context).xxx`).

## Launcher icons

The launcher icon source image is `assets/icons/icon.png`. To (re)generate the Android launcher icons from it, run:

```sh
dart run flutter_launcher_icons
```

The output is configured under `flutter_launcher_icons` in `pubspec.yaml` (adaptive icon background `#0b1313`).

## Code generation (build_runner)

The Hive models (`lib/models/*.dart`) use `@HiveType`/`@HiveField` annotations and rely on generated `*.g.dart` adapters. These generated files are not committed (`.gitignore`): generate them after cloning and after changing a model (the build scripts do it too):

```sh
dart run build_runner build --delete-conflicting-outputs
```

## App id and release signing

The app id is `com.backltrack.cuicuisine` (Android `applicationId`, Linux `APPLICATION_ID`). It used to be `com.example.cuicuisine`: on Android that was another app, so it has to be uninstalled once (sync first: changes not yet sent to the server would be lost) before installing the new one. On Linux, the data folder `~/.local/share/com.example.cuicuisine` is renamed automatically on the first launch (`lib/utilities/linux_data_dir.dart`).

### Release signing

Android only installs an update signed with the same key as the installed app, so release APKs are always signed with the release key, never with the per-machine debug key. Without `android/key.properties`, `scripts/build.sh` and any release build stop with an error.

Create the key once (keep it **outside** the repository, and back it up with its passwords: if it is lost, installed apps can no longer be updated):

```sh
mkdir -p ~/keys
keytool -genkey -v -keystore ~/keys/cuicuisine-release.jks -keyalg RSA -keysize 4096 -validity 10000 -alias cuicuisine
```

Then copy `android/key.properties.example` to `android/key.properties` (ignored by git) and fill in the keystore path and passwords. To build on another machine, copy the `.jks` file and `android/key.properties` there.

## Bumping the schema version after a data model change

Whenever you add/change/remove a `@HiveField` on `AppUser`, `Recipe`, `Book`, or any other Hive model in `lib/models/data_model.dart` (or `update_model.dart`/`sync_model.dart`), existing installs already have data on disk in the old shape. To migrate it, bump `HiveMigration.currentVersion` in `lib/database/hive_migration.dart`:

```dart
class HiveMigration {
  static const int currentVersion = 1; // bump this, e.g. to 2
  ...
  static Future<void> _migrate(HiveConnector db, int version) async {
    switch (version) {
      case 1:
        // ...
      case 2:
        // backfill/transform the data for the new schema here
        break;
    }
  }
}
```

`HiveMigration.run()` is called once on startup (`lib/database/hive_db.dart`). It reads the schema version last persisted on the device, then runs every `_migrate` case between that version (exclusive) and `currentVersion` (inclusive), in order, before saving the new version. So:

1. Bump `currentVersion` by 1.
2. Add a matching `case <newVersion>:` in `_migrate` that transforms existing Hive data to satisfy the new model shape (e.g. backfilling a new required field).
3. Leave older `case` blocks untouched — they must stay so devices that are several versions behind still migrate step by step.

This is independent from the app's release version in `pubspec.yaml` (`version: x.y.z`), which is only checked against a `minimum_app_version` served by the backend (`lib/database/mongodb_connector.dart`) to block outdated app installs — it has no bearing on local Hive data and doesn't need to change just because a model changed.

## Releasing a build

The backend no longer gets the web build/APK copied and committed into its repo — instead it fetches them from a GitHub release published here.

1. Generate a token (one-time setup): GitHub → Settings → Developer settings → [Fine-grained tokens](https://github.com/settings/tokens?type=beta) → New token, scoped to the `cuicuisine` repo only, with **Contents: Read and write** permission.
2. Copy `.env.example` to `.env` and set `GITHUB_TOKEN` to that token. `.env` is gitignored.
3. Build, then release:
   ```sh
   scripts/build.sh
   scripts/release.sh
   ```
   `release.sh` zips `build/web`, then creates a new GitHub release tagged `build-<timestamp>` with the zip and the dated APK (from `scripts/build.sh`) attached as assets.

The backend's `scripts/fetch-frontend-build.sh` always pulls whatever release GitHub marks as "latest" (the most recent non-draft, non-prerelease one — created automatically by every run of `release.sh`), so there's nothing else to configure on that side.

## Encrypted credentials (RSAEncrypter)

`lib/security/rsa.dart` defines `RSAEncrypter`, a singleton used to encrypt sensitive data (email, password, password-reset codes) before sending it to the backend — see its usages in `lib/database/mongodb_connector.dart`.

`RSAEncrypter.encryptData(plainText)`:
1. Loads the PEM-encoded RSA **public** key from `assets/keys/public_key.pem` via `rootBundle`.
2. Parses it with `RSAKeyParser` (from `pointycastle`).
3. Encrypts `plainText` with RSA/OAEP (SHA-1) using the `encrypt` package.
4. Returns the ciphertext as a base64 string.

The matching private key is held server-side only and never ships with the app. `assets/keys/public_key.pem` must therefore exist locally (it's declared as an asset folder via `assets/keys/` in `pubspec.yaml`) and must be the public key for whichever backend the app talks to — swap this file if you point the app at a different server.
