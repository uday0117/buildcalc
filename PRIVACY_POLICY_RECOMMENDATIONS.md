# BuildCalc – Privacy Policy Recommendations

## 1. Inconsistencies Identified in Previous `privacy_policy.html`
The previous `privacy_policy.html` (dated January 19, 2025) contained statements that contradicted the actual app binaries and Play Console rejection:
1. Claimed *"We do not track your usage"* — contradicted by `firebase_analytics: 10.8.9` (`FirebaseAnalyticsObserver` + `logEvent`).
2. Claimed *"BuildCalc uses minimal third-party services: Google Play Services, Flutter Framework. These services do not collect information used to identify you"* — omitted **Google AdMob (`google_mobile_ads: 9.2.0`)**, **Firebase Analytics**, and **Firebase Crashlytics (`firebase_crashlytics: 3.4.18`)**, which collect `AD_ID`, App Instance ID, Firebase Installation ID, and Crashlytics UUID.
3. Claimed *"Internet: Only used to open external links"* — omitted network requests made by AdMob, Firebase, and Play In-App Update/Review.
4. Had no mention of **Google User Messaging Platform (UMP)** consent or how users can manage ad preferences.

## 2. Updated Privacy Policy
`privacy_policy.html` has been updated in this repository to accurately disclose:
- **Local-only storage** for construction calculations, 2D/3D floor plans, quotations, and project budgets (`SharedPreferences`).
- **Google AdMob** (`AD_ID`, App Set ID, approximate IP location, ad interactions) for advertising and fraud prevention.
- **Google Analytics for Firebase** (screen views, custom events, App Instance ID, Firebase Installation ID) for analytics.
- **Firebase Crashlytics** (crash logs, stack traces, Crashlytics Installation UUID) for stability diagnostics.
- **UMP Consent & User Controls** (`Settings → Privacy & Ad Consent` and OS Advertising ID controls).

## 3. Manual Hosting Action Required
Your app's `SettingsScreen` links to:
`https://uday0117.github.io/buildcalc/privacy_policy.html`

> **Important:** After reviewing the updated `privacy_policy.html` in this repository, **push/deploy it to your GitHub Pages (`uday0117.github.io/buildcalc`)** so the live hosted URL matches both the app and your Google Play Data Safety declaration.
