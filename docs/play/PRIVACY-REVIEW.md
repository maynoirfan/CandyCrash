# Privacy and Data safety review

This is an internal checklist. The publisher must supply their legal name, contact address, effective date and jurisdiction-specific disclosures before publication.

- The current game has no sign-in. It keeps settings, progress, scores, stars, booster counts and reward dates on-device in a save and backup. Android app storage clearing removes progress. Confirm the merged manifest disables cloud backup on each distributed variant.
- The offline edition omits AdMob. In the ad-supported edition the Google Mobile Ads SDK may initialize and request ads before players choose to watch one. Review IP addresses, device identifiers, diagnostic data, approximate location and interactions against the actual dependencies and consent settings.
- Review [Google SDK disclosure guidance](https://developers.google.com/admob/android/privacy/play-data-disclosure), [UMP](https://developers.google.com/admob/android/privacy) and [Google privacy terms](https://policies.google.com/privacy). Document purposes, recipients, retention, deletion rights, security and regional privacy rights. Test reopening the privacy options wherever required.
- Verify audience settings for ages 13+, regional age-of-consent handling and advertising restrictions. Reconcile each Play form answer with the production build and traffic. Confirm consent on fresh installs, rejection, revocation and offline launch.
- Host the approved policy at a public stable URL, link it in the game and Play Console, and verify it from a signed build. Repeat review before introducing analytics, billing, cloud saves or accounts.
