# Tests
Use Godot 4.7.2 from the project root. First import assets with godot --headless --import. Use an isolated temporary home for UI tests to avoid player saves.

    build-tools/check.sh

Individual commands

    python3 tools/levels.py
    godot --headless -s tests/terrain_test.gd
    godot --headless -s tests/engine_test.gd
    godot --headless -s tools/simulate.gd
    godot --headless -s services/ads/test_ads.gd
    HOME=$(mktemp -d /tmp/candy.XXXXXXXX) godot --headless -s tests/ui_test.gd

Treat script errors as failures even if Godot exits zero. For balancing see tools/README.md. Before release test physical devices, gestures, edge cutouts, rotation lock, interruptions, offline play, upgrades, malformed saves, audio, reduced motion, consent, ad cancellation and duplicate callbacks. Profile low-end phones, tablets and modern devices. Inspect all five worlds.

## Android acceptance run

Use the Android Studio guide to install a debug build. On a fresh level 1, number rows and columns from 1. Swipe row 7 column 4 down to row 8. Next swipe row 7 column 5 right to column 6. Wait for each cascade. This is the first recorded win in tools/wins.json. Expect a victory screen and level 2 unlocked after a cold restart.

Pull requests run the offline APK in a new Android emulator and retain the screenshots and logs for seven days as emulator-evidence. Device launch and swipes are separate from the synthetic input and deterministic gameplay tests. Reproduce on a physical phone and tablet before release.

| Scenario | What to check |
|---|---|
| Airplane mode, first launch and retry | Play all levels with no blocking ad dialog |
| Pause, background, restore | No extra moves consumed, visible pause screen |
| Finish, restart, update same signing key | Stars, settings and boosters persist |
| Preview ad, close early, finish fully | No reward on dismissal, one hammer on earned event |
| Loss ad with 0 moves | One grant of five moves, no second offer |
| Privacy options and consent | Confirm choices, revocation and regional behavior |
| Level 37 and 46 | Token drops only on clears below it |
| Map, collection, reduced motion | Controls inside cutouts, candy shape visible, motion disabled |
| Frame time on low-end and modern devices | Report model, OS, thermal state, frame pacing and FPS |
