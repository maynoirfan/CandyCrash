# Ready queue
Use one branch per task. Move Ready → In Progress → Review → Testing → Completed. Mark Blocked with the concrete dependency.

| Gate | Owner | Task | Acceptance |
|---|---|---|---|
| M0 | DevOps | Enable public GitHub collaboration | Test a second authorized checkout, CI and protection for main |
| M1 | Android | Test on Android phones and tablets | Verify install, launch, touch input, backgrounding and upgrades |
| M5 | UI | Review accessibility and rendering | Check cutouts, color-independent goals, reduced motion and large screens |
| M6 | Gameplay | Playtest chocolate and locks | Cover deterministic propagation, legal swaps and clean removal |
| M6 | Gameplay | Review portal and corner layouts | Test gravity gaps, transport, no loops and legal hints |
| M6 | Gameplay | Balance delivery and secondary score goals | Validate delivery and multiple goals with new winning replays |
| M7 | Art | Polish world animations and original mascots | Review fireworks, transitions and profiling on devices |
| M8 | Levels | Run human campaign tests | Review difficulty outliers and replay every changed level |
| M9 | Ads | Validate rewarded ads on a device | Check consent, dismissal, no fill, offline retry and duplicate callbacks |
| M10 | QA | Run release regression matrix | Record device FPS, save recovery, audio and offline results |
| M11 | Release | Prepare Play listing and protected signing | Verify policy, rights, store assets, signed AAB and owner approval |
