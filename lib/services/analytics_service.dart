import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Centralized Firebase Analytics and Crashlytics wrapper.
/// All calls fail silently if Firebase is unavailable (e.g., in widget tests).
class AnalyticsService {
  static FirebaseAnalytics? _analytics;

  static FirebaseAnalytics? get _instance {
    try {
      return _analytics ??= FirebaseAnalytics.instance;
    } catch (_) {
      return null;
    }
  }

  /// Returns a navigator observer for automatic screen view tracking.
  static List<NavigatorObserver> get navigatorObservers {
    final analytics = _instance;
    if (analytics == null) return const [];
    return [FirebaseAnalyticsObserver(analytics: analytics)];
  }

  /// Attaches global Flutter and platform error handlers to Crashlytics.
  static void initializeCrashlytics() {
    if (kIsWeb) return;
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      FlutterError.onError = (errorDetails) {
        FlutterError.presentError(errorDetails);
        crashlytics.recordFlutterFatalError(errorDetails);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        return true;
      };
    } catch (_) {
      // Ignore if Crashlytics is unavailable in the current environment.
    }
  }

  /// Logs a custom event (e.g., calculator_used, pdf_exported, app_shared).
  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    try {
      await _instance?.logEvent(name: name, parameters: parameters);
    } catch (_) {
      // Ignore analytics failures
    }
  }
}
