import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../models/config_model.dart';

/// Centralized log buffer that sanitizes every message with RegEx before
/// storage or display so real IPs and SNIs are never exposed.
class LogService extends ChangeNotifier {
  LogService() {
    _addRaw('INFO', 'Initializing ${AppStrings.appName} Core...');
  }

  static const int _maxEntries = 300;
  static final RegExp _ipv4Regex = RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b');

  final List<String> _entries = <String>[];
  final Map<String, String> _redactionMap = <String, String>{
    '51.210.183.112': 'AF BlackBull {01}',
    'moss.gov.eg': 'Etisalat Social',
  };

  List<String> get entries => List<String>.unmodifiable(_entries);

  /// Registers all server hosts/IPs and SNI domains from [config] so any
  /// occurrence in logs is replaced with its friendly display name.
  void registerConfig(ConfigModel config) {
    for (final server in config.allServers) {
      if (server.host.isNotEmpty) {
        _redactionMap[server.host] = server.name;
      }
    }
    for (final host in config.allHosts) {
      if (host.sni.isNotEmpty && host.sni.length > 3) {
        _redactionMap[host.sni] = host.name;
      }
    }
    addLog('INFO', 'Loaded ${config.allServers.length} servers and ${config.allHosts.length} hosts.');
  }

  /// Sanitizes [input] using RegEx so no real server IP or SNI ever appears.
  String sanitize(String input) {
    var sanitized = input;

    // Sort longest keys first so subdomains/longer strings match before shorter ones.
    final sortedKeys = _redactionMap.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final rawKey in sortedKeys) {
      final replacement = _redactionMap[rawKey]!;
      final pattern = RegExp(RegExp.escape(rawKey), caseSensitive: false);
      sanitized = sanitized.replaceAll(pattern, replacement);
    }

    // Catch-all RegEx for any remaining IPv4 addresses.
    sanitized = sanitized.replaceAll(_ipv4Regex, '[REDACTED_IP]');
    return sanitized;
  }

  void addLog(String tag, String message) {
    _addRaw(tag, message);
    notifyListeners();
  }

  void _addRaw(String tag, String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    final cleanMessage = sanitize(message);
    final line = '[$hh:$mm:$ss] [${tag.toUpperCase()}] $cleanMessage';

    _entries.add(line);
    if (_entries.length > _maxEntries) {
      _entries.removeAt(0);
    }
    debugPrint(line);
  }

  void clear() {
    _entries.clear();
    _addRaw('INFO', 'Logs cleared.');
    notifyListeners();
  }

  String exportAll() => _entries.join('\n');
}
