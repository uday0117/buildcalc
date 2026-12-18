# BuildCalc – SDK Data Collection Inventory

Audit performed against `pubspec.yaml`, `pubspec.lock`, `lib/`, `android/app/src/main/AndroidManifest.xml`, `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`, and `ios/Runner/Info.plist`.

---

## 1. Active Network / Telemetry / Ad SDKs

| SDK Name | Package & Version (`pubspec.lock`) | Identifiers Collected | Other Data Collected | Transmitted Off-Device? | Shared with Third Parties? | Purpose | Optional? | Consent Required? |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Google Mobile Ads (AdMob + UMP)** | `google_mobile_ads: 9.2.0` | **Google Advertising ID (`AD_ID`)**, App Set ID | Approximate location (IP), ad interactions, device/OS metadata, diagnostics | Yes (HTTPS/TLS) | **Yes** (Google & ad mediation/bidder partners) | Advertising or marketing; Analytics; Fraud prevention, security & compliance | Yes (via UMP / non-personalized ads / OS ad-ID opt-out) | **Yes** in EEA/UK/CH (UMP implemented in `AdService.initialize()`) |
| **Google Analytics for Firebase** | `firebase_analytics: 10.8.9` | **App Instance ID (`app_instance_id`)**, **Firebase Installation ID (`FID`)**, Advertising ID (via Play Services) | Screen views (`FirebaseAnalyticsObserver`), custom events (`logEvent`), coarse location (IP), device/OS info | Yes (HTTPS/TLS) | **No** (first-party processor to developer's Firebase project, unless Google Signals/Ads linking is enabled) | Analytics | No (unless analytics collection is disabled) | Region-dependent (ePrivacy/GDPR if linked/used with ads) |
| **Firebase Crashlytics** | `firebase_crashlytics: 3.4.18` | **Crashlytics Installation UUID**, **Firebase Installation ID (`FID`)** | Crash logs, stack traces, app version, OS/device model & state | Yes (HTTPS/TLS) | **No** (first-party processor to developer's Firebase project) | App functionality (crash diagnostics) & Analytics | No (crash handlers attached in `AnalyticsService.initializeCrashlytics()`) | Generally legitimate interest / functional diagnostics |
| **Firebase Core** | `firebase_core: 2.27.0` | **Firebase Installation ID (`FID`)** (via Installations SDK) | Firebase project/app config | Yes (HTTPS/TLS) | No | App functionality (SDK initialization) | No | No |

**Official SDK Documentation:**
- Google Mobile Ads Data Disclosure: https://developers.google.com/admob/android/privacy/play-data-disclosure
- Firebase Analytics Data Collection: https://firebase.google.com/docs/analytics/android/start
- Firebase Crashlytics Data Collection: https://firebase.google.com/docs/crashlytics/android/get-started
- Google Play Data Safety Guide: https://support.google.com/googleplay/android-developer/answer/10787469

---

## 2. Local / Utility Packages (No Independent Tracking)

| Package | Installed Version | Off-Device Transmission? | Identifiers? | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `shared_preferences` | `2.2.3` | No (local XML/plist only) | None | Stores calculation history, saved items, projects, plans, and settings locally |
| `in_app_update` | `4.2.5` | Google Play Core IPC | None | Checks Google Play for app updates |
| `in_app_review` | `2.0.12` | Google Play Core / StoreKit IPC | None | Triggers native Play Store / App Store review sheet |
| `package_info_plus` | `5.0.1` | No | None | Reads app version & build number for UI display |
| `path_provider` | `2.1.6` | No | None | Resolves local temp/documents paths for PDF/image export |
| `pdf` | `3.12.0` | No | None | Generates BOQ, floor plan, and quotation PDFs locally |
| `printing` | `5.12.0` | No (OS print spooler) | None | Prints / previews PDFs |
| `share_plus` | `7.2.2` | No (OS share sheet) | None | Shares text/PDF/image via user-chosen app |
| `url_launcher` | `6.3.2` | Opens external browser/mailto | None | Opens Privacy Policy, Terms, and support email |

---

## 3. Merged AndroidManifest Permissions Evidence
From `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`:
- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`
- `android.permission.WAKE_LOCK`
- `com.google.android.gms.permission.AD_ID` *(merged by `google_mobile_ads` / Play Services Ads)*
- `android.permission.ACCESS_ADSERVICES_AD_ID`
- `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`
- `android.permission.ACCESS_ADSERVICES_TOPICS`
- `com.google.android.finsky.permission.BIND_GET_INSTALL_REFERRER_SERVICE` *(merged by `firebase_analytics`)*
