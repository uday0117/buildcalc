import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class UpdateService {
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.uksolutions.buildcalc';

  /// Checks Google Play for an available app update and starts a flexible
  /// in-app update on Android. Fails silently on non-Android platforms or
  /// sideloaded/debug builds.
  static Future<void> checkForUpdate(BuildContext context) async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return;
      }

      if (info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
        await InAppUpdate.completeFlexibleUpdate();
      } else if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (_) {
      // Sideloaded, debug, or offline builds cannot query Play Store updates.
    }
  }
}
