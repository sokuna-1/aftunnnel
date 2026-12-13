import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../core/storage.dart';
import '../models/config_model.dart';

/// Decrypts `assets/data.enc` or cached backend config using AES-256-GCM
/// with the fixed 32-byte key.
class EncryptionService {
  EncryptionService._();

  static final SecretKey _key =
      SecretKey(utf8.encode('AF_TUNNEL_ULTRA_SECURE_KEY_2026!'));
  static final AesGcm _algorithm = AesGcm.with256bits();

  /// Loads cached `data.enc` if available, otherwise falls back to `assets/data.enc`.
  static Future<Map<String, dynamic>> loadData() async {
    final cached = await AppStorage.loadEncryptedConfigCache();
    if (cached != null && cached.trim().isNotEmpty) {
      try {
        return await decryptBase64(cached);
      } catch (e) {
        debugPrint('[AF TUNNEL] Cached config invalid, falling back to asset: $e');
      }
    }
    final b64 = await rootBundle.loadString(AppStrings.encryptedDataAsset);
    return decryptBase64(b64);
  }

  /// Fetches the latest encrypted `data.enc` from the FastAPI backend,
  /// verifies decryption, and saves it locally.
  static Future<ConfigModel> fetchAndUpdateConfig({
    String baseUrl = AppStrings.defaultBackendUrl,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.parse('$baseUrl/api/config');
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('Backend returned HTTP ${response.statusCode}');
      }
      final body = await response.transform(utf8.decoder).join();
      final decoded = await decryptBase64(body);
      final config = ConfigModel.fromJson(decoded);
      await AppStorage.saveEncryptedConfigCache(body.trim());
      return config;
    } finally {
      client.close();
    }
  }

  /// Decrypts a Base64-encoded `nonce (12B) + ciphertext + gcmTag (16B)` blob.
  static Future<Map<String, dynamic>> decryptBase64(String b64) async {
    final blob = base64.decode(b64.trim());
    if (blob.length < 28) {
      throw const FormatException('Encrypted payload is too short.');
    }

    final nonce = blob.sublist(0, 12);
    final macBytes = blob.sublist(blob.length - 16);
    final ciphertext = blob.sublist(12, blob.length - 16);

    final box = SecretBox(
      ciphertext,
      nonce: nonce,
      mac: Mac(macBytes),
    );

    final clear = await _algorithm.decrypt(box, secretKey: _key);
    final decoded = jsonDecode(utf8.decode(clear));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Decrypted config root is not a JSON object.');
    }
    return decoded;
  }

  /// Decrypts `assets/data.enc`, parses into [ConfigModel], and logs the
  /// parsed server and host counts/lists via `debugPrint`.
  static Future<ConfigModel> loadAndParseConfig() async {
    final jsonMap = await loadData();
    final config = ConfigModel.fromJson(jsonMap);

    debugPrint(
      '[AF TUNNEL] Config v${config.version} decrypted: '
      '${config.allServers.length} servers, ${config.allHosts.length} hosts.',
    );

    for (final server in config.allServers) {
      debugPrint('  Server -> ${server.name} [${server.protocol}] (${server.flag})');
    }
    for (final host in config.allHosts) {
      debugPrint('  Host   -> ${host.name} [${host.badgeLabel}] (${host.category})');
    }

    return config;
  }
}
