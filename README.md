# Candy Crash

[Android Studio import and testing guide](docs/ANDROID_STUDIO.md) · [Android downloads](https://github.com/maynoirfan/CandyCrash/releases)
An original portrait match-3 game for Android with 50 deterministic puzzles across five candy worlds. Swap adjacent sweets, break ice and earn stars. Optional rewarded ads require the Android plugin build.

Open project.godot in Godot 4.7.2 and press F5. On desktop use a mouse. On Android tap two neighbors or swipe. The game saves locally. Start with [testing](docs/TESTING.md) or [Android export](docs/RELEASE.md).

[Agent instructions](AGENTS.md) · [Status](docs/STATUS.md) · [Master plan](docs/MASTER_PLAN.md) · [Architecture](docs/ARCHITECTURE.md) · [Task queue](docs/BACKLOG.md)

Public development build. Candy Crash is a working title. Fonts are covered by ui/font-license.txt. Original illustrations and music are included. See https://godotengine.org/license/ for Godot licensing.

## Public GitHub setup

[Download Android previews](https://github.com/maynoirfan/CandyCrash/releases). Use the offline APK for normal play. The larger Gradle build includes Google test ads. Both use the same application ID. These debug builds have not been tested on physical devices.

Clone https://github.com/maynoirfan/CandyCrash.git and follow AGENTS.md. Anyone can read the project. Write access requires authorization. Maintainers can use build-tools/sync.sh for a fast-forward sync of main. Never commit private keys or real credentials.

After syncing, run `python3 build-tools/seed-issues.py` to seed the milestones and backlog. Create the project board using the columns in docs/BACKLOG.md. Configure required checks for main and reviewers for the production environment. For local checks import once with `godot --headless --import`, then run `build-tools/check.sh`.
