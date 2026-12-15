# Candy Crash master plan

Build an original casual puzzle game for ages 13+, Android first and iOS later. The initial campaign works offline. Keep all 50 puzzles solvable without ads. No lives or forced ads. Use original branding, characters, art and levels. Clear the working name before public release.

## Release gates
| Gate | Deliverable | Evidence required |
|---|---|---|
| M0 | Public GitHub repo, instructions, issue queue, protected main | Authorized second checkout and passing PR |
| M1 | Godot 4.7.2, Java, Android SDK, Android Studio Gradle integration | Clean APK build, install, launch and touch check |
| M2 | Board, matching, gravity, cascades, hints, shuffle | Deterministic engine tests |
| M3 | Special effects, boosters, interactions | Pairing and inventory tests |
| M4 | Five playable levels | Tutorial, win, retry and save smoke tests |
| M5 | Map, settings, pause, progress, daily reward | Restart and upgrade tests |
| M6 | Collection, scores, special creation and layered obstacles | Objective tests and human difficulty review |
| M7 | Distinct silhouettes, landscapes, sound, music, particles | Accessibility and frame-time review |
| M8 | 50 levels in five worlds | Replayed ordinary-swap wins and human testing |
| M9 | Optional rewarded ads and consent | Device tests with test IDs, offline retries and exactly-once rewards |
| M10 | Performance and regression checks | 60 FPS typical, 30 FPS supported low-end, no critical defects |
| M11 | Owner-approved Play launch | Signed AAB, policy checks, listing, closed test and staged rollout |

See STATUS.md for actual progress. Gate completion requires evidence. Run independent module tasks in parallel after agreeing on interfaces. Integration, QA and release follow feature work. Keep issues small and use the handoff in AGENTS.md.

## Product and economics
See GAME_DESIGN.md. Optional preview ad gives a hammer for this attempt only. Optional loss ad gives five moves once. Begin with test ads, respect consent and permit full offline use. No purchases in the first release.

## After launch
1. Expand to 150 levels, weekly missions, achievements, daily challenges, login streaks, collectibles, seasonal art, Play Games and cloud saves. Version local data and define conflict resolution before syncing.
2. Add authenticated profiles, friends, leaderboards, teams, tournaments, remote events, server validation, admin tools and privacy-reviewed analytics. Add virtual currency, optional booster packs and verified Play Billing only after economy review.
3. Add iOS via Godot Xcode export on macOS, Game Center, consent and ad adapters, cross-platform accounts and localization. Target 500+ validated original levels.

Owner controls store accounts, identity verification, payment details, production keys and publication. Treat these as future releases with independent acceptance checks.
