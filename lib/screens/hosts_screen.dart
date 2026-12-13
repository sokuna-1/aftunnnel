import 'package:flutter/material.dart';

import '../core/theme_provider.dart';
import '../models/host_model.dart';
import '../widgets/host_card.dart';

/// Displays searchable SNI/Payload hosts grouped by carrier/category.
class HostsScreen extends StatefulWidget {
  const HostsScreen({
    super.key,
    required this.hostsByCategory,
    required this.selectedHost,
    required this.onSelectHost,
  });

  final Map<String, List<HostModel>> hostsByCategory;
  final HostModel? selectedHost;
  final ValueChanged<HostModel> onSelectHost;

  @override
  State<HostsScreen> createState() => _HostsScreenState();
}

class _HostsScreenState extends State<HostsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _categoryDisplayName(String key) {
    switch (key) {
      case 'etisalat_line':
        return 'Etisalat Line';
      case 'vodafone_line':
        return 'Vodafone Line';
      case 'orange_line':
        return 'Orange Line';
      case 'etisalat_router':
        return 'Etisalat Router';
      case 'vodafone_router':
        return 'WE & Vodafone Router';
      case 'orange_router':
        return 'Orange Router';
      case 'esim':
        return 'eSIM';
      case 'international':
        return 'International';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final lowerQuery = _query.trim().toLowerCase();

    final sections = <Widget>[];
    for (final entry in widget.hostsByCategory.entries) {
      final filtered = lowerQuery.isEmpty
          ? entry.value
          : entry.value
              .where(
                (h) =>
                    h.name.toLowerCase().contains(lowerQuery) ||
                    h.badgeLabel.toLowerCase().contains(lowerQuery) ||
                    h.categoryTitle.toLowerCase().contains(lowerQuery),
              )
              .toList(growable: false);

      if (filtered.isEmpty) continue;

      sections.add(
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: afTheme.glowColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _categoryDisplayName(entry.key),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: afTheme.goldAccent,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );

      for (final host in filtered) {
        final isSelected = widget.selectedHost?.name == host.name;
        sections.add(
          HostCard(
            host: host,
            isSelected: isSelected,
            onTap: () {
              widget.onSelectHost(host);
              Navigator.of(context).maybePop();
            },
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: afTheme.glowColor,
                      size: 28,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: TextStyle(color: afTheme.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search hosts...',
                        hintStyle: TextStyle(color: afTheme.textSecondary),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: afTheme.textSecondary,
                        ),
                        filled: true,
                        fillColor: afTheme.cardBackground,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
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
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: sections,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
