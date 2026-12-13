import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';

/// Persists user selections and sensitive configuration using SharedPreferences
/// and FlutterSecureStorage.
class AppStorage {
  AppStorage._();

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _encryptedConfigCacheKey = 'af_tunnel_cached_data_enc';

  static Future<void> saveSelectedServerName(String serverName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppStrings.selectedServerStorageKey, serverName);
    } catch (e) {
      debugPrint('AppStorage saveSelectedServerName error: $e');
    }
  }

  static Future<String?> loadSelectedServerName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppStrings.selectedServerStorageKey);
    } catch (e) {
      debugPrint('AppStorage loadSelectedServerName error: $e');
      return null;
    }
  }

  static Future<void> saveSelectedHostName(String hostName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppStrings.selectedHostStorageKey, hostName);
    } catch (e) {
      debugPrint('AppStorage saveSelectedHostName error: $e');
    }
  }

  static Future<String?> loadSelectedHostName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppStrings.selectedHostStorageKey);
    } catch (e) {
      debugPrint('AppStorage loadSelectedHostName error: $e');
      return null;
    }
  }

  static Future<void> saveEncryptedConfigCache(String base64Payload) async {
    try {
      await _secureStorage.write(
        key: _encryptedConfigCacheKey,
        value: base64Payload,
      );
    } catch (e) {
      debugPrint('AppStorage saveEncryptedConfigCache error: $e');
    }
  }

  static Future<String?> loadEncryptedConfigCache() async {
    try {
      return await _secureStorage.read(key: _encryptedConfigCacheKey);
    } catch (e) {
      debugPrint('AppStorage loadEncryptedConfigCache error: $e');
      return null;
    }
  }
}
