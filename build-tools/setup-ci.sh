#!/usr/bin/env bash
set -euo pipefail
source_url=https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable
dest="$HOME/.local/share/godot/export_templates/4.7.2.stable"
mkdir -p "$HOME/bin" "$dest"
cd "$RUNNER_TEMP"
curl -fsSL --retry 3 "$source_url/Godot_v4.7.2-stable_linux.x86_64.zip" -o godot.zip
unzip -q godot.zip
install -m755 Godot_v4.7.2-stable_linux.x86_64 "$HOME/bin/godot"
echo "$HOME/bin" >> "$GITHUB_PATH"
if [[ ! -s $dest/android_source.zip ]]; then
  curl -fsSL --retry 3 "$source_url/Godot_v4.7.2-stable_export_templates.tpz" -o templates.tpz
  unzip -jq templates.tpz 'templates/android*' -d "$dest"
fi
"$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" 'platforms;android-36' 'build-tools;36.1.0' 'ndk;29.0.14206865'
