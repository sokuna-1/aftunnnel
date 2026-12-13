import 'host_model.dart';
import 'server_model.dart';

/// Holds the full decrypted server and host catalog from `data.enc`.
class ConfigModel {
  const ConfigModel({
    required this.version,
    required this.serversByCategory,
    required this.hostsByCategory,
  });

  final String version;
  final Map<String, List<ServerModel>> serversByCategory;
  final Map<String, List<HostModel>> hostsByCategory;

  List<ServerModel> get allServers =>
      serversByCategory.values.expand((list) => list).toList(growable: false);

  List<HostModel> get allHosts =>
      hostsByCategory.values.expand((list) => list).toList(growable: false);

  factory ConfigModel.fromJson(Map<String, dynamic> json) {
    final version = (json['version'] ?? '2.0.0').toString();

    final rawServers = json['servers'];
    final parsedServers = <String, List<ServerModel>>{};
    if (rawServers is Map<String, dynamic>) {
      for (final entry in rawServers.entries) {
        final list = entry.value;
        if (list is List) {
          parsedServers[entry.key] = list
              .whereType<Map<String, dynamic>>()
              .map((item) => ServerModel.fromJson(item, category: entry.key))
              .toList(growable: false);
        }
      }
    }

    final rawHosts = json['hosts'];
    final parsedHosts = <String, List<HostModel>>{};
    if (rawHosts is Map<String, dynamic>) {
      for (final entry in rawHosts.entries) {
        final list = entry.value;
        if (list is List) {
          parsedHosts[entry.key] = list
              .whereType<Map<String, dynamic>>()
              .map((item) => HostModel.fromJson(item, category: entry.key))
              .toList(growable: false);
        }
      }
    }

    return ConfigModel(
      version: version,
      serversByCategory: parsedServers,
      hostsByCategory: parsedHosts,
    );
  }
}
