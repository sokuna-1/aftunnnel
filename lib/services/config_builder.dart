import 'dart:convert';

import '../models/host_model.dart';
import '../models/server_model.dart';

/// Builds Xray/V2Ray JSON configurations with SNI and WebSocket Host injection.
class ConfigBuilder {
  ConfigBuilder._();

  static const String _defaultUuid = '12345678-1234-1234-1234567B9o';

  /// Generates the V2Ray config map for the selected [server] and [host].
  static Map<String, dynamic> buildConfigMap({
    required ServerModel server,
    required HostModel host,
  }) {
    final serverUuid =
        (server.uuid != null && server.uuid!.isNotEmpty)
            ? server.uuid!
            : _defaultUuid;
    final serverPath =
        (server.path != null && server.path!.isNotEmpty) ? server.path! : '/';

    return <String, dynamic>{
      'log': <String, dynamic>{
        'loglevel': 'warning',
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
        },
      ],
      'outbounds': <Map<String, dynamic>>[
        <String, dynamic>{
          'protocol': 'vless',
          'settings': <String, dynamic>{
            'vnext': <Map<String, dynamic>>[
              <String, dynamic>{
                'address': server.host,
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
              'serverName': host.sni,
              'allowInsecure': true,
            },
            'wsSettings': <String, dynamic>{
              'path': serverPath,
              'headers': <String, dynamic>{
                'Host': host.sni,
              },
            },
          },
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
