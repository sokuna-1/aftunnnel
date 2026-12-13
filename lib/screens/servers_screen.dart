import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/server_model.dart';
import '../widgets/server_card.dart';

/// Displays searchable list of decrypted VPN servers and an Auto Select option.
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ServerModel> get _filteredServers {
    if (_query.trim().isEmpty) return widget.servers;
    final lower = _query.trim().toLowerCase();
    return widget.servers
        .where(
          (s) =>
              s.name.toLowerCase().contains(lower) ||
              s.protocol.toLowerCase().contains(lower) ||
              s.flag.toLowerCase().contains(lower),
        )
        .toList(growable: false);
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(
                children: [
                  if (widget.showBackButton)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        color: afTheme.glowColor,
                        size: 32,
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                style: TextStyle(color: afTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search servers...',
                  hintStyle: TextStyle(color: afTheme.textSecondary),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: afTheme.textSecondary,
                  ),
                  filled: true,
                  fillColor: afTheme.cardBackground,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: afTheme.glowColor.withOpacity(0.45),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: afTheme.glowColor,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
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
                  const SizedBox(height: 4),
                  ..._filteredServers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final server = entry.value;
                    final simulatedPing = server.pingMs ?? (45 + (index % 5) * 15);
                    final displayServer = server.copyWith(pingMs: simulatedPing);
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
    );
  }
}
