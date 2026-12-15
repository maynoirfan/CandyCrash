# Android builds

Use Linux, Godot 4.7.2 on PATH, matching export templates, a JDK 21 installation and the Android SDK with platform tools, API 36 and build tools 36.1.0 and NDK 29.0.14206865. Install templates through Godot's export template manager. Set JAVA_HOME and ANDROID_HOME to absolute paths. Keep local SDK files and keys outside the repository.

From the repository root run one of the following commands.

- `build-tools/android.sh offline` builds the debug APK without native ads.
- `build-tools/android.sh ads` uses Gradle and the native bridge with Google test IDs.
- `build-tools/android.sh studio` creates the Gradle project for inspection and debugging in Android Studio. Extract dist/CandyCrash-Studio.zip and open its CandyCrash folder. Modify tracked sources and rerun to regenerate.
- `adb install -r dist/CandyCrash.apk` installs the latest debug build on a connected test device.

Each invocation prints a fresh temporary directory. Remove it after finishing the session. Keep the same debug signing key for upgrade testing.

## Release gate

Configure a protected GitHub production environment with reviewers. Set ANDROID_KEYSTORE_BASE64 (upload keystore encoded as base64), ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD (same store and key password), ADMOB_APP_ID and ADMOB_REWARDED_ID as environment secrets. Keep these unavailable to pull request workflows. Verify app branding and application ID, increment version/code and set version/name in the preset. Confirm Play target API requirements.

Run the Android workflow manually against a reviewed v-prefixed tag with release checked. Download the signed bundle artifact and inspect signing certificate, minimum SDK, target SDK, ABI coverage and permissions with bundletool before internal testing. The workflow never publishes.

Verify cold startup, touch input, background/restore, saves across upgrades, portrait safe areas, frame rate, offline retries, both rewarded placements and consent flows on real hardware. Complete the privacy policy, third-party notices, Data safety, audience, ads, content rating, listing and required Play tests before owner-approved staged rollout. Monitor Android vitals and halt rollout on crashes or lost progress.
