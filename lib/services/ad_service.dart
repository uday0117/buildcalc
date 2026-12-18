import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static const String prodBannerAdUnitId =
      'ca-app-pub-1451522103593938/3840200242';
  static const String prodInterstitialAdUnitId =
      'ca-app-pub-1451522103593938/4850651700';

  /// Only enable ads in release builds so no ads (including test ads) are shown while testing.
  static bool get adsEnabled => kReleaseMode;

  static String get bannerAdUnitId => prodBannerAdUnitId;

  static String get interstitialAdUnitId => prodInterstitialAdUnitId;

  static bool _sdkInitialized = false;
  static InterstitialAd? _interstitialAd;
  static DateTime? _lastInterstitialShownAt;
  static int _calculationCountSinceAd = 0;

  /// Requests Google UMP consent if required and initializes MobileAds
  /// only when consent permits ad requests. Never blocks offline startup.
  static Future<void> initialize() async {
    if (!adsEnabled) return;

    try {
      final completer = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
              if (formError != null) {
                debugPrint('UMP consent form error: ${formError.message}');
              }
            });
          } catch (e) {
            debugPrint('UMP loadAndShowConsentFormIfRequired error: $e');
          } finally {
            if (!completer.isCompleted) completer.complete();
          }
        },
        (error) {
          debugPrint('UMP consent info update failed: ${error.message}');
          if (!completer.isCompleted) completer.complete();
        },
      );

      // Do not block app startup if the device is offline
      await completer.future.timeout(
        const Duration(seconds: 4),
        onTimeout: () {},
      );

      await _initializeMobileAdsIfAllowed();
    } catch (e) {
      debugPrint('AdService initialize error: $e');
    }
  }

  static Future<void> _initializeMobileAdsIfAllowed() async {
    if (!adsEnabled || _sdkInitialized) return;
    final canRequest = await ConsentInformation.instance.canRequestAds();
    if (!canRequest) return;

    await MobileAds.instance.initialize();
    _sdkInitialized = true;
    preloadInterstitial();
  }

  /// Returns true when Google UMP requires a privacy options entry point in Settings
  /// (e.g., for EEA/UK/Swiss users under GDPR).
  static Future<bool> isPrivacyOptionsRequired() async {
    if (!adsEnabled) return false;
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  /// Opens the Google UMP Privacy Options form so users can update ad consent.
  static Future<void> showPrivacyOptionsForm() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((formError) {
        if (formError != null) {
          debugPrint('UMP privacy options error: ${formError.message}');
        }
      });
      await _initializeMobileAdsIfAllowed();
    } catch (e) {
      debugPrint('showPrivacyOptionsForm error: $e');
    }
  }

  static BannerAd? createBannerAd({
    bool collapsible = false,
    VoidCallback? onLoaded,
    void Function(LoadAdError error)? onFailed,
  }) {
    if (!adsEnabled || !_sdkInitialized) return null;
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: collapsible
          ? const AdRequest(extras: {'collapsible': 'bottom'})
          : const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          onLoaded?.call();
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner ad failed to load: $error');
          ad.dispose();
          onFailed?.call(error);
        },
      ),
    );
  }

  static void preloadInterstitial() {
    if (!adsEnabled || !_sdkInitialized || _interstitialAd != null) return;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              _lastInterstitialShownAt = DateTime.now();
              preloadInterstitial();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('Interstitial failed to show: $error');
              ad.dispose();
              _interstitialAd = null;
              preloadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial ad failed to load: $error');
        },
      ),
    );
  }

  /// Records a completed calculation event without displaying a full-screen ad.
  /// Full-screen ads are NEVER shown immediately upon calculation to prevent
  /// obstructing calculation results, complying with Google Play Better Ads Policy.
  static void recordCalculation() {
    _calculationCountSinceAd++;
  }

  /// Backward-compatible method: registers that a calculation was performed
  /// without immediately opening a full-screen ad screen over the results.
  static Future<void> showInterstitialAfterCalculation() async {
    recordCalculation();
  }

  /// Displays an interstitial ad during natural navigation transitions (e.g. when exiting
  /// a calculator screen back to home) provided adequate activity has occurred:
  /// - At least 4 calculations completed
  /// - Minimum 4 minutes cooldown between full-screen ads
  /// - Ad is preloaded and ready
  static Future<bool> maybeShowInterstitialOnExit({
    int minCalculations = 4,
  }) async {
    if (_calculationCountSinceAd < minCalculations) {
      return false;
    }
    final shown = await maybeShowInterstitial(cooldownMinutes: 4);
    if (shown) {
      _calculationCountSinceAd = 0;
    }
    return shown;
  }

  /// Shows the interstitial ad respecting the cooldown period.
  /// Returns true if an ad was displayed.
  static Future<bool> maybeShowInterstitial({int cooldownMinutes = 4}) async {
    if (!adsEnabled || !_sdkInitialized) return false;
    final now = DateTime.now();
    if (_lastInterstitialShownAt != null &&
        now.difference(_lastInterstitialShownAt!).inMinutes < cooldownMinutes) {
      return false;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      preloadInterstitial();
      return false;
    }

    await ad.show();
    return true;
  }
}
