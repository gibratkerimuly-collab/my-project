#!/usr/bin/env bash
# One-time setup: generates the android/ and ios/ platform folders around the
# existing lib/, assets/ and pubspec.yaml, then installs dependencies.
set -e
flutter create . --platforms=ios,android --project-name wayfa --org com.wayfa
flutter pub get
flutter analyze
echo "Done. Run:  flutter run"
