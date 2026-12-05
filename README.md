# أذكار ريلز (Azkar Reels)

Adhkar (morning and evening remembrances) in a vertical, reels-style feed. Flutter app, iOS build.

- Bundle ID: `app.azkari.azkari`
- Display name: أذكار ريلز
- Privacy policy: https://lemahotline-ctrl.github.io/azkari-privacy/privacy.html

## iOS build

GitHub Actions workflow `.github/workflows/ios-testflight.yml` builds and signs the app
with automatic signing via the App Store Connect API key, validates the IPA with Apple,
and (only when `upload` is checked) uploads it to TestFlight.

Adhkar text: Morning-And-Evening-Adhkar-DB (MIT), see ATTRIBUTION.md.
