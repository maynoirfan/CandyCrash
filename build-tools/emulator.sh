#!/usr/bin/env bash
# Use a fresh CI emulator only. Do not change host devices.
set -euo pipefail
sdk="${ANDROID_HOME:?}"
export PATH="$sdk/platform-tools:$PATH"
serial=emulator-5554
device() { adb -s "$serial" "$@"; }
image='system-images;android-34;google_apis;x86_64'
mkdir -p evidence
"$sdk/cmdline-tools/latest/bin/sdkmanager" platform-tools emulator "$image" >/dev/null
echo no | "$sdk/cmdline-tools/latest/bin/avdmanager" create avd -n candy -k "$image"
adb start-server
"$sdk/emulator/emulator" -avd candy -port 5554 -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect >evidence/emulator.log 2>&1 &
pid=$!
trap 'device logcat -d -s godot AndroidRuntime >evidence/logcat.txt || true; kill "$pid" || true' EXIT
timeout 150 adb -s "$serial" wait-for-device
for i in {1..90}; do
  if device shell getprop sys.boot_completed | grep -q 1; then break; fi
  sleep 2
done
device shell input keyevent 82
device shell wm size 720x1280
device shell wm density 300
sleep 3
device shell input keyevent 82
device install "$1"
app=com.maynoirfan.candycrash
launch() {
  device shell monkey -p "$app" -c android.intent.category.LAUNCHER 1
  sleep 10
  device shell pidof "$app"
}
shot() { device exec-out screencap -p >"evidence/$1.png"; }
launch
shot home
for y in 715 1012 938 900; do
  device shell input tap 360 "$y"
  sleep 2
done
shot board
device shell input swipe 319 819 319 901 200
sleep 2
device shell input swipe 401 819 483 819 200
sleep 3
shot result
device shell pidof "$app"
device shell am force-stop "$app"
launch
shot restart
save=$(device shell run-as "$app" find files -name progress.json | tr -d '\r' | head -1)
if [[ -z "$save" ]]; then
  device logcat -d -s godot AndroidRuntime | tail -40
  exit 1
fi
device shell run-as "$app" cat "$save" | tee evidence/save.json | python3 -c 'import json,sys; assert json.load(sys.stdin)["stars"]["1"] >= 1'
