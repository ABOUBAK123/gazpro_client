import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Binds this app install to a single store, using a token copied to the
/// clipboard by the store's public APK download page (see
/// AppDownloadController on the backend). No QR scanning or manual entry
/// is needed in-app — this is a deferred-deep-link workaround for
/// sideloaded APKs, which don't get Play Store's install referrer.
class StoreLockService {
  static const _prefsKey = 'locked_store_id';
  static const _clipboardPrefix = 'GAZPRO_STORE:';

  static Future<String?> getLockedStoreId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsKey);
  }

  static Future<void> _persist(String storeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, storeId);
  }

  /// Attempts to bind to a store from the clipboard on first launch.
  /// Returns the store id if binding succeeded, else null (leaves the app
  /// in its default multi-store behavior).
  static Future<String?> tryBindFromClipboard() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text?.trim() ?? '';
      if (!text.startsWith(_clipboardPrefix)) return null;

      final storeId = text.substring(_clipboardPrefix.length).trim();
      if (storeId.isEmpty) return null;

      await _persist(storeId);
      return storeId;
    } catch (_) {
      return null;
    }
  }
}
