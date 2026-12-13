import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/server_model.dart';
import '../widgets/server_card.dart';

/// Cyberpunk servers screen with protocol filter buttons and mecha-framed cards.
class ServersScreen extends StatefulWidget {
  const ServersScreen({
    super.key,
    required this.servers,
    required this.selectedServer,
    required this.isAutoSelect,
    required this.onSelectServer,
    required this.onAutoSelect,
    this.showBackButton = true,
  });

  final List<ServerModel> servers;
  final ServerModel? selectedServer;
  final bool isAutoSelect;
  final ValueChanged<ServerModel> onSelectServer;
  final VoidCallback onAutoSelect;
  final bool showBackButton;

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedProtocol = 'ALL';

  static const List<String> _protocols = <String>[
    'ALL',
    'VLESS',
    'OVPN',
    'SSH',
    'UDP',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ServerModel> get _filteredServers {
    final lower = _query.trim().toLowerCase();
    return widget.servers.where((s) {
      final matchesProto = _selectedProtocol == 'ALL' ||
          s.protocol.toUpperCase() == _selectedProtocol;
      final matchesQuery = lower.isEmpty ||
          s.name.toLowerCase().contains(lower) ||
          s.protocol.toLowerCase().contains(lower) ||
          s.flag.toLowerCase().contains(lower);
      return matchesProto && matchesQuery;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    final autoPlaceholder = ServerModel(
      name: 'Auto Select Server',
      host: 'auto',
      port: '443',
      protocol: 'AUTO',
      flag: 'eu',
      pingMs: 42,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: afTheme.glowColor.withOpacity(0.55),
              width: 1.4,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: Row(
                  children: [
                    if (widget.showBackButton)
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.chevron_left_rounded,
                          color: afTheme.glowColor,
                          size: 30,
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.dns_rounded,
                            color: afTheme.glowColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.navServers,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: afTheme.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  style: TextStyle(color: afTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search server...',
                    hintStyle: TextStyle(color: afTheme.textSecondary),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: afTheme.glowColor,
                    ),
                    filled: true,
                    fillColor: afTheme.cardBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(
                        color: afTheme.glowColor.withOpacity(0.5),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(
                        color: afTheme.glowColor,
                        width: 1.7,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Protocol filter buttons
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: _protocols.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final proto = _protocols[index];
                    final isSelected = _selectedProtocol == proto;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedProtocol = proto),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? afTheme.glowColor
                              : afTheme.cardBackground,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: afTheme.glowColor
                                .withOpacity(isSelected ? 1.0 : 0.45),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            proto == 'ALL' ? 'الكل' : proto,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isSelected
                                  ? theme.colorScheme.onPrimary
                                  : afTheme.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  children: [
                    ServerCard(
                      server: autoPlaceholder,
                      isSelected: widget.isAutoSelect,
                      isAutoSelect: true,
                      onTap: () {
                        widget.onAutoSelect();
                        if (widget.showBackButton) {
                          Navigator.of(context).maybePop();
                        }
                      },
                    ),
                    ..._filteredServers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final server = entry.value;
                      final simulatedPing =
                          server.pingMs ?? (45 + (index % 5) * 15);
                      final displayServer =
                          server.copyWith(pingMs: simulatedPing);
                      final isSelected = !widget.isAutoSelect &&
                          widget.selectedServer?.name == server.name;

                      return ServerCard(
                        server: displayServer,
                        isSelected: isSelected,
                        onTap: () {
                          widget.onSelectServer(displayServer);
                          if (widget.showBackButton) {
                            Navigator.of(context).maybePop();
                          }
                        },
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
