#!/bin/bash

# generated code (Hive adapters *.g.dart) is not committed: generate it first
flutter pub get || exit 1
dart run build_runner build --delete-conflicting-outputs || exit 1

flutter build linux --release
if [ -f "build/linux/x64/release/bundle/cuicuisine" ]; then
    tar -czf scripts/linux/bundle.tar.gz -C build/linux/x64/release bundle
    cd scripts/linux
    makepkg -si
    rm -rf pkg src bundle.tar.gz cuicuisine-*
else
    echo "Linux build failed."
fi
