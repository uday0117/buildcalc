# BuildCalc – Privacy & Data Safety Fix Changelog

## Code Changes
1. **`lib/services/ad_service.dart`**
   - Integrated **Google User Messaging Platform (UMP)** consent via `ConsentInformation.instance.requestConsentInfoUpdate(...)` and `ConsentForm.loadAndShowConsentFormIfRequired(...)` inside `AdService.initialize()`.
   - Gated `MobileAds.instance.initialize()`, `createBannerAd()`, `preloadInterstitial()`, and `maybeShowInterstitial()` behind `ConsentInformation.instance.canRequestAds()` (`_sdkInitialized`).
   - Added a 4-second timeout on UMP network checks so offline app startup is never blocked.
   - Added `isPrivacyOptionsRequired()` and `showPrivacyOptionsForm()` to allow EEA/UK/Swiss users to manage ad consent at any time.
2. **`lib/screens/settings_screen.dart`**
   - Added a conditional **Privacy & Ad Consent** tile under *Legal & Support* (shown automatically when `AdService.isPrivacyOptionsRequired()` returns `true`).
3. **`privacy_policy.html`**
   - Updated disclosures to accurately cover Google AdMob, Firebase Analytics, Firebase Crashlytics, UMP consent, encrypted-in-transit telemetry, and local-only storage for calculations/plans/projects.

## Compliance & Audit Documents Created
- `GOOGLE_PLAY_DATA_SAFETY_AUDIT.md` — Exact Google Play Console Data Safety & Advertising ID answers.
- `SDK_DATA_COLLECTION_INVENTORY.md` — Complete dependency & merged-manifest audit (`pubspec.lock` versions + `AndroidManifest.xml` permissions).
- `PRIVACY_POLICY_RECOMMENDATIONS.md` — Summary of policy gaps fixed and GitHub Pages deployment reminder.
- `PRIVACY_FIX_CHANGELOG.md` — This changelog.
