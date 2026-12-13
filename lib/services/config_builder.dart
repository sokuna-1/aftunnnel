import 'dart:convert';

import '../models/host_model.dart';
import '../models/server_model.dart';

/// Builds a complete Xray/V2Ray JSON configuration that routes traffic
/// through the selected [server] with the selected [host] injected as
/// both TLS SNI (`serverName`) and WebSocket `Host` header.
class ConfigBuilder {
  ConfigBuilder._();

  static const String _defaultUuid = 'c1af7975-db67-407f-a194-38d70d545618';

  /// Returns `true` if [uuid] matches standard 8-4-4-4-12 hex UUID format.
  static bool isValidUuid(String? uuid) {
    if (uuid == null || uuid.isEmpty) return false;
    final regex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    return regex.hasMatch(uuid.trim());
  }

  /// Generates the V2Ray config map for the selected [server] and [host].
  static Map<String, dynamic> buildConfigMap({
    required ServerModel server,
    required HostModel host,
  }) {
    final serverUuid = isValidUuid(server.uuid) ? server.uuid!.trim() : _defaultUuid;
    final serverPath =
        (server.path != null && server.path!.isNotEmpty) ? server.path! : '/';
    final injectedHost = host.sni.trim();

    return <String, dynamic>{
      'log': <String, dynamic>{
        'loglevel': 'warning',
      },
      'dns': <String, dynamic>{
        'servers': <String>[
          '1.1.1.1',
          '8.8.8.8',
        ],
      },
      'inbounds': <Map<String, dynamic>>[
        <String, dynamic>{
          'tag': 'socks',
          'port': 10808,
          'listen': '127.0.0.1',
          'protocol': 'socks',
          'settings': <String, dynamic>{
            'auth': 'noauth',
            'udp': true,
          },
          'sniffing': <String, dynamic>{
            'enabled': true,
            'destOverride': <String>['http', 'tls'],
          },
        },
      ],
      'outbounds': <Map<String, dynamic>>[
        <String, dynamic>{
          'tag': 'proxy',
          'protocol': 'vless',
          'settings': <String, dynamic>{
            'vnext': <Map<String, dynamic>>[
              <String, dynamic>{
                'address': server.host.trim(),
                'port': server.portInt,
                'users': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': serverUuid,
                    'encryption': 'none',
                  },
                ],
              },
            ],
          },
          'streamSettings': <String, dynamic>{
            'network': 'ws',
            'security': 'tls',
            'tlsSettings': <String, dynamic>{
              'serverName': injectedHost,
              'allowInsecure': true,
            },
            'wsSettings': <String, dynamic>{
              'path': serverPath,
              'headers': <String, dynamic>{
                'Host': injectedHost,
              },
            },
          },
        },
        <String, dynamic>{
          'tag': 'direct',
          'protocol': 'freedom',
          'settings': <String, dynamic>{},
        },
        <String, dynamic>{
          'tag': 'block',
          'protocol': 'blackhole',
          'settings': <String, dynamic>{},
        },
      ],
    };
  }

  /// Serializes the V2Ray config map into a JSON string for `flutter_v2ray`.
  static String buildConfigJson({
    required ServerModel server,
    required HostModel host,
  }) {
    return jsonEncode(buildConfigMap(server: server, host: host));
  }
}
