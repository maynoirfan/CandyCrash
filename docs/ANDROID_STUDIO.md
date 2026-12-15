# Run Candy Crash in Android Studio

## Fastest path

1. Download CandyCrash-Studio.zip from the [preview releases](https://github.com/maynoirfan/CandyCrash/releases). Extract it fully. The GitHub Source code ZIP is the editable Godot project.
2. Install current Android Studio. In SDK Manager install Android SDK Platform 36, Build Tools 36.1.0, Platform Tools and Android Emulator. In SDK Tools select Show Package Details to find specific versions. Install NDK 29.0.14206865 if requested.
3. Choose File → Open and select the extracted CandyCrash directory containing settings.gradle and gradlew. Use the Gradle wrapper and JDK 21. Let Gradle sync finish. First sync needs internet access.
4. Select standardDebug in Build Variants. If needed create an Android App run configuration for the root application module with Launch set to Default Activity.
5. In Device Manager create a Pixel with an API 36 Google APIs image matching the host CPU. Start it, select it and click Run. On a phone enable Developer options and USB debugging, connect over USB and accept the device authorization prompt.
6. Tap Play, choose level 1, press Play and dismiss the tutorial. Swap neighbors by tapping or swiping. Pause, resume and win a level. Reopen the app to confirm the next level stays unlocked. Test in airplane mode. With connectivity, check the optional hammer and extra-move ads only when available. Use Google test ads only.

The Studio debug package ends in .studio so it can coexist with the preview APK. Saves are separate. Filter Logcat by package:com.maynoirfan.candycrash.studio. To build from the terminal run ./gradlew assembleStandardDebug on macOS/Linux or gradlew.bat assembleStandardDebug on Windows. On Unix run chmod +x gradlew if your extractor dropped executable permissions.

## Pull changes and edit the game

In Android Studio choose Get from VCS or File → New → Project from Version Control and clone https://github.com/maynoirfan/CandyCrash.git. Use Git → Pull for subsequent updates. Open project.godot in Godot 4.7.2 and press F5 to edit and play the game. The repository root is a Godot project. The Studio download contains an exported snapshot with compiled scripts, Java and the debug runtime.

To regenerate from local changes on Linux, follow docs/RELEASE.md for JDK, Android SDK and matching Godot export templates, then run build-tools/android.sh studio. Extract dist/CandyCrash-Studio.zip into a fresh directory. Alternatively open a PR and download the studio-project artifact from its passing Android workflow. Keep edits to the native bridge in plugin/ so they survive regeneration.

For direct testing without Gradle, drag CandyCrash-debug.apk into a running emulator or install it with adb install -r CandyCrash-debug.apk. If signatures differ, use a fresh emulator to preserve existing progress.

Godot Engine is MIT licensed. See https://godotengine.org/license/ and https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt for notices. Font terms are included.
