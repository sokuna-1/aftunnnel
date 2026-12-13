import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

import '../models/host_model.dart';
import '../models/server_model.dart';
import '../widgets/connect_button.dart';
import 'config_builder.dart';

/// Wraps `FlutterV2ray` core lifecycle, VPN permissions, connection state,
/// and server delay measurement.
class V2RayService extends ChangeNotifier {
  V2RayService() {
    _flutterV2ray = FlutterV2ray(
      onStatusChanged: _handleStatusChanged,
    );
  }

  late final FlutterV2ray _flutterV2ray;
  bool _initialized = false;

  ConnectionStatus _status = ConnectionStatus.disconnected;
  String _durationText = '00:00:00';
  int _downloadSpeedBytes = 0;
  int _uploadSpeedBytes = 0;
  String? _lastError;

  ConnectionStatus get status => _status;
  String get durationText => _durationText;
  double get downloadSpeedMbps => (_downloadSpeedBytes * 8) / 1000000.0;
  double get uploadSpeedMbps => (_uploadSpeedBytes * 8) / 1000000.0;
  String? get lastError => _lastError;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await _flutterV2ray.initializeV2Ray();
      _initialized = true;
      debugPrint('[AF TUNNEL] V2Ray Core initialized.');
    } catch (e) {
      _lastError = e.toString();
      debugPrint('[AF TUNNEL] V2Ray Core init error: $e');
    }
  }

  void _handleStatusChanged(V2RayStatus v2rayStatus) {
    final state = v2rayStatus.state.toUpperCase();
    if (state == 'CONNECTED') {
      _status = ConnectionStatus.connected;
    } else if (state == 'CONNECTING') {
      _status = ConnectionStatus.connecting;
    } else {
      _status = ConnectionStatus.disconnected;
    }

    _durationText = v2rayStatus.duration;
    _downloadSpeedBytes = v2rayStatus.downloadSpeed;
    _uploadSpeedBytes = v2rayStatus.uploadSpeed;
    notifyListeners();
  }

  /// Requests VPN permission, builds the SNI-injected config, and starts V2Ray.
  Future<bool> connect({
    required ServerModel server,
    required HostModel host,
  }) async {
    _lastError = null;
    _status = ConnectionStatus.connecting;
    notifyListeners();

    try {
      await initialize();
      final hasPermission = await _flutterV2ray.requestPermission();
      if (!hasPermission) {
        _status = ConnectionStatus.disconnected;
        _lastError = 'VPN permission denied.';
        notifyListeners();
        return false;
      }

      final configJson = ConfigBuilder.buildConfigJson(
        server: server,
        host: host,
      );

      await _flutterV2ray.startV2Ray(
        remark: '${server.name} • ${host.name}',
        config: configJson,
        proxyOnly: false,
      );

      debugPrint(
        '[AF TUNNEL] Tunnel started for ${server.name} with ${host.name}.',
      );
      return true;
    } catch (e) {
      _status = ConnectionStatus.disconnected;
      _lastError = e.toString();
      debugPrint('[AF TUNNEL] Connect failed: $e');
      notifyListeners();
      return false;
    }
  }

  /// Stops the active V2Ray tunnel.
  Future<void> disconnect() async {
    try {
      await _flutterV2ray.stopV2Ray();
      _status = ConnectionStatus.disconnected;
      _durationText = '00:00:00';
      _downloadSpeedBytes = 0;
      _uploadSpeedBytes = 0;
      debugPrint('[AF TUNNEL] Tunnel disconnected.');
      notifyListeners();
    } catch (e) {
      _lastError = e.toString();
      debugPrint('[AF TUNNEL] Disconnect error: $e');
    }
  }

  /// Measures real server latency in milliseconds.
  Future<int> measureDelay({
    required ServerModel server,
    required HostModel host,
  }) async {
    try {
      await initialize();
      final configJson = ConfigBuilder.buildConfigJson(
        server: server,
        host: host,
      );
      return await _flutterV2ray.getServerDelay(config: configJson);
    } catch (e) {
      debugPrint('[AF TUNNEL] Delay check failed: $e');
      return -1;
    }
  }
}
