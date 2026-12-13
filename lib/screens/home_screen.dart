import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/storage.dart';
import '../core/theme_provider.dart';
import '../models/config_model.dart';
import '../models/host_model.dart';
import '../models/server_model.dart';
import '../services/log_service.dart';
import '../services/v2ray_service.dart';
import '../widgets/connect_button.dart';
import 'hosts_screen.dart';
import 'logs_screen.dart';
import 'servers_screen.dart';
import 'settings_screen.dart';

/// Main shell replicating `assets/images/ui_reference.png` with Home, Servers,
/// Logs, and Settings navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.config,
    this.initialServer,
    this.initialHost,
  });

  final ConfigModel config;
  final ServerModel? initialServer;
  final HostModel? initialHost;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late ServerModel _selectedServer;
  late HostModel _selectedHost;
  bool _isAutoSelect = false;

  @override
  void initState() {
    super.initState();
    _selectedServer = widget.initialServer ?? widget.config.allServers.first;
    _selectedHost = widget.initialHost ?? widget.config.allHosts.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<V2RayService>().initialize();
      }
    });
  }

  Future<void> _toggleConnection() async {
    final v2ray = context.read<V2RayService>();
    final logs = context.read<LogService>();
    if (v2ray.status == ConnectionStatus.disconnected) {
      logs.addLog('VPN', 'Connecting to ${_selectedServer.host}...');
      final ok = await v2ray.connect(
        server: _selectedServer,
        host: _selectedHost,
      );
      if (ok) {
        logs.addLog('TLS', 'SNI Handshake OK (${_selectedHost.sni})');
        logs.addLog(
          'VPN',
          'Connected (${v2ray.lastPingMs}ms) — Initialization Sequence Completed',
        );
      } else {
        logs.addLog('ERROR', v2ray.lastError ?? 'Connection failed.');
      }
    } else {
      await v2ray.disconnect();
      logs.addLog('VPN', 'Disconnected from ${_selectedServer.name}');
    }
  }

  Future<void> _openServers() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServersScreen(
          servers: widget.config.allServers,
          selectedServer: _selectedServer,
          isAutoSelect: _isAutoSelect,
          onSelectServer: (server) {
            setState(() {
              _selectedServer = server;
              _isAutoSelect = false;
            });
            AppStorage.saveSelectedServerName(server.name);
          },
          onAutoSelect: () {
            setState(() {
              _isAutoSelect = true;
              _selectedServer = widget.config.allServers.first;
            });
            AppStorage.saveSelectedServerName(_selectedServer.name);
          },
        ),
      ),
    );
  }

  Future<void> _openHosts() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HostsScreen(
          hostsByCategory: widget.config.hostsByCategory,
          selectedHost: _selectedHost,
          onSelectHost: (host) {
            setState(() {
              _selectedHost = host;
            });
            AppStorage.saveSelectedHostName(host.name);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final v2ray = context.watch<V2RayService>();

    final pages = <Widget>[
      _buildHomeTab(context, afTheme, theme, v2ray),
      ServersScreen(
        servers: widget.config.allServers,
        selectedServer: _selectedServer,
        isAutoSelect: _isAutoSelect,
        showBackButton: false,
        onSelectServer: (server) {
          setState(() {
            _selectedServer = server;
            _isAutoSelect = false;
            _currentIndex = 0;
          });
          AppStorage.saveSelectedServerName(server.name);
        },
        onAutoSelect: () {
          setState(() {
            _isAutoSelect = true;
            _selectedServer = widget.config.allServers.first;
            _currentIndex = 0;
          });
          AppStorage.saveSelectedServerName(_selectedServer.name);
        },
      ),
      const LogsScreen(),
      SettingsScreen(
        pingMs: v2ray.lastPingMs > 0
            ? v2ray.lastPingMs
            : (_selectedServer.pingMs ?? 42),
        speedMbps: v2ray.downloadSpeedMbps,
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: afTheme.glowColor.withOpacity(0.45),
              width: 1.2,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: AppStrings.navHome,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dns_rounded),
              label: AppStrings.navServers,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: AppStrings.navLogs,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded),
              label: AppStrings.navSettings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(
    BuildContext context,
    AfTunnelTheme afTheme,
    ThemeData theme,
    V2RayService v2ray,
  ) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [
            _buildHeroHeader(afTheme, theme),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  _SelectorCard(
                    leading: Text(
                      _selectedServer.flagEmoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                    title: _isAutoSelect
                        ? 'Auto Select (${_selectedServer.name})'
                        : _selectedServer.name,
                    subtitle:
                        '${afTheme.magicLabel} • ${_selectedServer.protocol.toUpperCase()}',
                    onTap: _openServers,
                  ),
                  const SizedBox(height: 12),
                  _SelectorCard(
                    leading: Icon(
                      Icons.shield_rounded,
                      color: afTheme.glowColor,
                      size: 26,
                    ),
                    title: _selectedHost.name,
                    subtitle:
                        '${_selectedHost.categoryTitle} • ${_selectedHost.badgeLabel}',
                    onTap: _openHosts,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    v2ray.durationText,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: afTheme.glowColor,
                      fontFamily: AppDimensions.monoFontFamily,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                      shadows: [
                        Shadow(
                          color: afTheme.glowColor.withOpacity(0.65),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _SpeedPill(
                        icon: Icons.arrow_downward_rounded,
                        label: 'DOWN',
                        value: v2ray.downloadSpeedFormatted,
                      ),
                      const SizedBox(width: 12),
                      _SpeedPill(
                        icon: Icons.arrow_upward_rounded,
                        label: 'UP',
                        value: v2ray.uploadSpeedFormatted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConnectButton(
                    status: v2ray.status,
                    onTap: _toggleConnection,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(AfTunnelTheme afTheme, ThemeData theme) {
    return SizedBox(
      height: 235,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(gradient: afTheme.headerGradient),
            child: Image.asset(
              afTheme.heroAssetPath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) {
                return Center(
                  child: Icon(
                    afTheme.isAstaDark
                        ? Icons.local_fire_department_rounded
                        : Icons.air_rounded,
                    size: 96,
                    color: afTheme.glowColor.withOpacity(0.28),
                  ),
                );
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.55, 1.0],
                colors: [
                  Colors.transparent,
                  theme.scaffoldBackgroundColor.withOpacity(0.65),
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 14,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Text(
                  AppStrings.appName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: afTheme.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.2,
                    shadows: [
                      Shadow(
                        color: afTheme.glowColor,
                        blurRadius: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.appTagline,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: afTheme.goldAccent,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedPill extends StatelessWidget {
  const _SpeedPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: afTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: afTheme.glowColor.withOpacity(0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: afTheme.glowColor.withOpacity(0.18),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: afTheme.glowColor),
          const SizedBox(width: 5),
          Text(
            '$label: ',
            style: theme.textTheme.labelSmall?.copyWith(
              color: afTheme.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.labelSmall?.copyWith(
              color: afTheme.textPrimary,
              fontFamily: AppDimensions.monoFontFamily,
              fontWeight: FontWeight.w800,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorCard extends StatelessWidget {
  const _SelectorCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: afTheme.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
          border: Border.all(color: afTheme.glowColor, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: afTheme.glowColor.withOpacity(0.28),
              blurRadius: 14,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: afTheme.cardElevatedBackground,
                border: Border.all(
                  color: afTheme.glowColor.withOpacity(0.6),
                ),
              ),
              child: Center(child: leading),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: afTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: afTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: afTheme.glowColor,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
