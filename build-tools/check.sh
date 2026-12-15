#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export HOME="$(mktemp -d /tmp/candy.XXXXXXXX)"
unset XDG_DATA_HOME XDG_CONFIG_HOME XDG_CACHE_HOME
python3 tools/levels.py
for test in tests/*_test.gd services/ads/test_ads.gd tools/simulate.gd; do
  log="$HOME/$(basename "$test").log"
  if ! godot --headless --script "$test" >"$log" 2>&1 || grep -Eq 'SCRIPT ERROR:|^ERROR:' "$log"; then
    tail -40 "$log"
    exit 1
  fi
  tail -1 "$log"
done
