# Contracts
- ui/main.gd owns screen transitions, custom canvas drawing, touch emulated as mouse, tweens, pending rewards and input locks. ui/sound.gd plays local WAV audio.
- game/engine.gd takes a level dictionary and seed. Index = row * 8 + column. cells, specials and blocks are aligned arrays. swap, magic_swap, hammer and shuffle return success synchronously. Render after resolution. Use legal_moves for hints.
- data/levels/NN.json stores seed, colors, moves, objective, color, target, layers and star thresholds. See tools/README.md for editing and replay regeneration.
- ui/save.gd persists version 1 progress in user://progress.json and backup. Preserve stars, scores, settings, UTC claim date and booster counts. Attempt-only ad items stay in memory.
- services/ads/ads.gd wraps optional CandyAds Android singleton. Begin an attempt on preview. Only earned grants a reward. closed releases input. Other platforms run offline.
- Android build output is generated. Keep native plugin source under plugin/ and repeatable build steps under build-tools/.
