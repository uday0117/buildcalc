# BuildCalc – Google Play Data Safety Audit & Exact Console Answers

## 1. Root Cause of Rejection (Version Code 3)
Google Play Console rejected the Data Safety declaration with:
> **Invalid Data Safety Declaration** — *Evidence: Device or other IDs not declared* (Affected version code: 3)

### Why This Happened
BuildCalc integrates:
1. **`google_mobile_ads` (`9.2.0`)** — merges `com.google.android.gms.permission.AD_ID` and `ACCESS_ADSERVICES_AD_ID` into the release `AndroidManifest.xml`, and collects/shares **Google Advertising ID (`AD_ID`)** and **App Set ID** with Google AdMob.
2. **`firebase_analytics` (`10.8.9`)** — collects **App Instance ID**, **Firebase Installation ID**, and **Advertising ID** for analytics.
3. **`firebase_crashlytics` (`3.4.18`)** — collects **Crashlytics Installation UUID** and **Firebase Installation ID** for crash diagnostics.

Because the previous Play Console Data Safety form did **not** declare **Device or other IDs** (and related AdMob/Firebase telemetry), Google's static/dynamic manifest & SDK analysis flagged the mismatch.

---

## 2. Exact Google Play Console Data Safety Answers

### Overview Questions
- **Does your app collect or share any of the required user data types?** → **Yes**
- **Is all of the user data collected by your app encrypted in transit?** → **Yes** (Firebase & Google Mobile Ads transmit exclusively over HTTPS/TLS)
- **Do you provide a way for users to request that their data is deleted?** → **No** *(or "Not applicable" — BuildCalc has no user accounts; local data is deleted on-device/on uninstall, and Firebase/AdMob use pseudonymous installation/advertising IDs rather than user-deletable account profiles. Do not claim a server-side deletion portal unless one exists.)*

---

### Data Types to Declare

#### A. Device or other IDs *(MANDATORY — fixes the rejection)*
- **Data type:** `Device or other IDs`
- **Collected:** **Yes**
- **Shared:** **Yes** *(Google Mobile Ads shares `AD_ID` / identifiers with AdMob & ad partners)*
- **Processed ephemerally:** **No**
- **Required or optional:** **Optional** *(Users can opt out of personalized ads / reset Advertising ID in Android Settings, and EEA/UK users can decline via UMP consent)*
- **Purposes:**
  - `Analytics` (Firebase Analytics, AdMob)
  - `Advertising or marketing` (Google AdMob)
  - `Fraud prevention, security, and compliance` (Google AdMob)
- **Encrypted in transit:** **Yes**

#### B. App activity → App interactions *(RECOMMENDED / MANDATORY for Firebase Analytics + AdMob)*
- **Data type:** `App interactions` (screen views via `FirebaseAnalyticsObserver`, custom events via `AnalyticsService.logEvent`, ad clicks/impressions)
- **Collected:** **Yes**
- **Shared:** **Yes** *(AdMob ad interaction signals)*
- **Processed ephemerally:** **No**
- **Required or optional:** **No** (Collected automatically by Firebase Analytics & AdMob when ads are active; mark **Optional** only if user can opt out via consent)
- **Purposes:**
  - `Analytics`
  - `Advertising or marketing`
  - `Fraud prevention, security, and compliance`
- **Encrypted in transit:** **Yes**

#### C. App info and performance → Crash logs & Diagnostics *(MANDATORY for Firebase Crashlytics + AdMob)*
- **Data type:** `Crash logs` and `Diagnostics`
- **Collected:** **Yes** (`FirebaseCrashlytics` records fatal Flutter/platform errors; AdMob collects SDK performance diagnostics)
- **Shared:** **No** *(Crashlytics is first-party to your Firebase project; mark **Yes** if including AdMob ad-performance diagnostics)*
- **Processed ephemerally:** **No**
- **Required or optional:** **No** (Required for stability & crash reporting)
- **Purposes:**
  - `App functionality`
  - `Analytics`
- **Encrypted in transit:** **Yes**

#### D. Location → Approximate location *(MANDATORY for Google Mobile Ads + Firebase Analytics)*
- **Data type:** `Approximate location` *(derived from IP address by AdMob & Firebase Analytics for regional ad serving and country/city analytics; no GPS permission is requested)*
- **Collected:** **Yes**
- **Shared:** **Yes** *(Google AdMob)*
- **Processed ephemerally:** **No**
- **Required or optional:** **Optional** (via UMP / ad consent)
- **Purposes:**
  - `Analytics`
  - `Advertising or marketing`
  - `Fraud prevention, security, and compliance`
- **Encrypted in transit:** **Yes**

---

### Data Types NOT Collected (Answer "No" / Leave Unchecked)
- Personal info (Name, Email, Phone, Address) → **No**
- Financial info (Cards, Bank) → **No**
- Precise location (GPS) → **No**
- Photos, Videos, Audio, Contacts, Calendar, Messages → **No**
- Local calculations, floor plans, quotations, and projects → **Not collected** (stored strictly locally in `SharedPreferences`).

---

## 3. Advertising ID Declaration in Play Console
In **Play Console → App content → Advertising ID**:
- **Does your app use an advertising ID?** → **Yes**
- **Why does your app use an advertising ID?**
  - Check **Advertising or marketing**
  - Check **Analytics**
  - Check **Fraud prevention, security, and compliance**
