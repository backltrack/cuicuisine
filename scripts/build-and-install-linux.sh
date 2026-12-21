#!/bin/bash

# generated code is not committed: generate it first
# (Hive adapters *.g.dart, and lib/generated/ = translations from lib/l10n/*.arb)
flutter pub get || exit 1
dart run intl_utils:generate || exit 1
dart run build_runner build --delete-conflicting-outputs || exit 1

# same version / build number scheme as scripts/build.sh
version=$(grep '^version:' pubspec.yaml | sed 's/^version: *//; s/+.*//')
flutter build linux --release --build-name="$version" --build-number="$(date '+%y%m%d%H')"
if [ -f "build/linux/x64/release/bundle/cuicuisine" ]; then
    tar -czf scripts/linux/bundle.tar.gz -C build/linux/x64/release bundle
    cd scripts/linux
    makepkg -si
    rm -rf pkg src bundle.tar.gz cuicuisine-*
else
    echo "Linux build failed."
fi
