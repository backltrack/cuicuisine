#!/bin/bash

# generated code (Hive adapters *.g.dart) is not committed: generate it first
flutter pub get || exit 1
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
