#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# != 1 ]]; then
  echo 'Usage: scripts/test_android.sh DEVICE_ID' >&2
  exit 2
fi
# Flutter can cache the package ID of an older APK before rebuilding. Build the
# isolated package first, validate its actual manifest, and disable test cleanup.
flutter build apk --debug -t integration_test/acceptance_test.dart --target-platform android-arm64
sdk_path="$(sed -n 's/^sdk.dir=//p' android/local.properties)"
aapt_path="$(find "$sdk_path/build-tools" -mindepth 2 -maxdepth 2 -name aapt | sort -V | tail -1)"
package_id="$("$aapt_path" dump badging build/app/outputs/flutter-apk/app-debug.apk | sed -n "s/^package: name='\([^']*\)'.*/\1/p")"
if [[ "$package_id" != 'com.gimy.app.acceptance' ]]; then
  echo "Refusing device tests: unexpected package $package_id" >&2
  exit 1
fi
exec flutter test integration_test/acceptance_test.dart -d "$1" --no-uninstall
