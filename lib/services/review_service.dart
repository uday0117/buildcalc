import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'analytics_service.dart';

class ReviewService {
  static const String packageId = 'com.uksolutions.buildcalc';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageId';
  static final InAppReview _inAppReview = InAppReview.instance;

  static const String _lastPromptMsKey = 'review_last_prompt_ms';
  static const String _promptCountKey = 'review_prompt_count';
  static const String _calculationCountKey = 'calculation_review_count';
  static const int _cooldownDays = 14;
  static const int _maxPrompts = 3;

  static Uri get playStoreReviewUri => Uri.parse(
    'https://play.google.com/store/apps/details?id=$packageId&showAllReviews=true',
  );

  /// Automatically requests an in-app review at high-satisfaction milestones
  /// (e.g. after 4 calculations or 2 high-value exports). Uses a 14-day
  /// cooldown instead of a permanent one-shot flag so suppressed OS dialogs
  /// can retry later without spamming.
  static Future<void> checkAndPromptReview({bool highValue = false}) async {
    AnalyticsService.logEvent(
      highValue ? 'high_value_export' : 'calculation_completed',
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      final promptCount = prefs.getInt(_promptCountKey) ?? 0;
      if (promptCount >= _maxPrompts) return;

      final lastPromptMs = prefs.getInt(_lastPromptMsKey) ?? 0;
      if (lastPromptMs > 0) {
        final daysSinceLast = DateTime.now()
            .difference(DateTime.fromMillisecondsSinceEpoch(lastPromptMs))
            .inDays;
        if (daysSinceLast < _cooldownDays) return;
      }

      final increment = highValue ? 2 : 1;
      final count = (prefs.getInt(_calculationCountKey) ?? 0) + increment;
      final threshold = promptCount == 0 ? 4 : 8;

      if (count >= threshold) {
        await prefs.setInt(_calculationCountKey, 0);
        await prefs.setInt(
          _lastPromptMsKey,
          DateTime.now().millisecondsSinceEpoch,
        );
        await prefs.setInt(_promptCountKey, promptCount + 1);
        await requestReview();
      } else {
        await prefs.setInt(_calculationCountKey, count);
      }
    } catch (_) {
      // Ignore background rating trigger errors
    }
  }

  static Future<void> requestReview() async {
    try {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
        return;
      }
    } catch (_) {
      // Fallback to the Play Store review page if the native in-app review flow is not supported.
    }

    final storeUrl = playStoreReviewUri;
    final marketUrl = Uri.parse('market://details?id=$packageId');

    if (await canLaunchUrl(marketUrl)) {
      await launchUrl(marketUrl, mode: LaunchMode.externalApplication);
      return;
    }

    if (await canLaunchUrl(storeUrl)) {
      await launchUrl(storeUrl, mode: LaunchMode.externalApplication);
    }
  }
}
