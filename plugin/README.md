# Rewarded Android builds

The offline export has no ad SDK. For the ad-enabled build, unpack the matching Godot Android source template into `android/build/`, run `python3 plugin/install.py` and export with Gradle enabled. Repeat installation after replacing the Android template. The installer selects Google's sample app and rewarded unit by default.

For production only, supply `ADMOB_APP_ID` and `ADMOB_REWARDED_ID` from the same publisher and run `python3 plugin/install.py --release`. Configure the app and applicable consent messages in AdMob. Confirm target audience, regional age handling, data safety disclosures and the app privacy policy before distributing. Do not use production units for development.

Run `godot --headless --script services/ads/test_ads.gd` for the callback contract. On a device, verify consent, changing privacy preferences, loss of connectivity, dismissal without reward, successful hammer and move rewards, and that each reward disappears after one use per attempt. Verify the game remains playable after each cancellation. The service assumes Google-served rewarded ads with the earned callback before dismissal. Revisit callback ordering before enabling mediation.
