#!/bin/bash

# the APK must be signed with the release key (README, "Release signing"):
# fail before building anything
cd "$(dirname "$0")/.." || exit 1
if [ ! -f android/key.properties ]; then
    echo "Error: android/key.properties is missing (see android/key.properties.example and the README, \"Release signing\")." >&2
    exit 1
fi

# generated code is not committed: generate it first
# (Hive adapters *.g.dart, and lib/generated/ = translations from lib/l10n/*.arb)
flutter pub get || exit 1
dart run intl_utils:generate || exit 1
dart run build_runner build --delete-conflicting-outputs || exit 1

# version from pubspec.yaml, build number = build date (yymmddHH): the app
# compares both with the latest APK published by the server to offer updates
version=$(grep '^version:' pubspec.yaml | sed 's/^version: *//; s/+.*//')
build=$(date '+%y%m%d%H')

flutter build web --base-href "/ui/" --build-name="$version" --build-number="$build"
flutter build apk --build-name="$version" --build-number="$build"

if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
    apk="cuicuisine-$version-$build.apk"
    mv build/app/outputs/flutter-apk/app-release.apk "build/app/outputs/flutter-apk/$apk"
    echo "APK built successfully and renamed to $apk"
fi
