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
