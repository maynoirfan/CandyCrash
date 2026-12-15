#!/usr/bin/env bash
# Isolate the generated Android Studio project, presets and editor preferences.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK}"
: "${JAVA_HOME:?Set JAVA_HOME to the JDK}"
templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.7.2.stable"
mkdir -p dist
out="${CANDY_OUTPUT:-$PWD/dist}"
mkdir -p "$out"
stage=$(mktemp -d)
echo "Build directory: $stage"
tar --exclude=.git --exclude=.godot --exclude=android --exclude=dist --exclude=export_templates -cf - . | tar xf - -C "$stage"
cd "$stage"
export XDG_CONFIG_HOME="$stage/.config"
mkdir -p .config/godot
cat > .config/godot/editor_settings-4.7.tres <<PREF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
PREF
mode=debug
ext=apk
params=()
case "${1:-offline}" in
  offline) ;;
  ads|studio) ;;
  release)
    : "${GODOT_ANDROID_KEYSTORE_RELEASE:?}" "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?}" "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?}"
    mode=release
    ext=aab
    params=(--release)
    sed -i 's/export_format=0/export_format=1/;s/x86_64=true/x86_64=false/' export_presets.cfg
    ;;
  *) echo 'Expected offline, ads, studio or release'; exit 2 ;;
esac
if [[ ${1:-offline} != offline ]]; then
  sed -i 's/use_gradle_build=false/use_gradle_build=true/' export_presets.cfg
  printf 'gradle_build/min_sdk="26"\ngradle_build/target_sdk="36"\n' >> export_presets.cfg
  mkdir -p android/build
  unzip -q "$templates/android_source.zip" -d android/build
  chmod +x android/build/gradlew
  touch android/build/.gdignore
  echo '4.7.2.stable' > android/.build_version
  python3 plugin/install.py "${params[@]}"
fi
godot --headless --import
godot --headless --export-"$mode" Android "$out/CandyCrash.$ext"
test -s "$out/CandyCrash.$ext"
if [[ $ext == apk ]]; then
  unzip -Z1 "$out/CandyCrash.apk" > package-files.txt
  test "$(grep -Ec "^assets/data/levels/[0-9]{2}.json$" package-files.txt)" = 50
fi
if [[ ${1:-offline} == studio || ${1:-offline} == ads ]]; then
  python3 build-tools/studio.py android/build "$out/CandyCrash-Studio.zip"
  echo "Extract $out/CandyCrash-Studio.zip and open CandyCrash in Android Studio"
fi
