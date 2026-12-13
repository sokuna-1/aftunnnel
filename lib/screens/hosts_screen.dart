import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/host_model.dart';
import '../widgets/host_card.dart';

/// Cyberpunk hosts screen with category filter buttons, glowing pill search bar,
/// and branded carrier host cards.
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
  String _selectedCategory = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _categoryLabel(String key) {
    switch (key) {
      case 'all':
        return 'الكل';
      case 'etisalat_line':
        return 'اتصالات';
      case 'vodafone_line':
        return 'فودافون';
      case 'orange_line':
        return 'أورنج';
      case 'etisalat_router':
        return 'راوتر اتصالات';
      case 'vodafone_router':
        return 'راوتر وي';
      case 'orange_router':
        return 'راوتر أورنج';
      case 'esim':
        return 'eSIM';
      case 'international':
        return 'دولي';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final lowerQuery = _query.trim().toLowerCase();

    final categoryKeys = <String>['all', ...widget.hostsByCategory.keys];
    final visibleHosts = <HostModel>[];

    for (final entry in widget.hostsByCategory.entries) {
      if (_selectedCategory != 'all' && entry.key != _selectedCategory) {
        continue;
      }
      for (final h in entry.value) {
        if (lowerQuery.isEmpty ||
            h.name.toLowerCase().contains(lowerQuery) ||
            h.badgeLabel.toLowerCase().contains(lowerQuery) ||
            h.categoryTitle.toLowerCase().contains(lowerQuery)) {
          visibleHosts.add(h);
        }
      }
    }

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
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                child: Row(
                  children: [
                    const SizedBox(width: 36),
                    Expanded(
                      child: Text(
                        AppStrings.appName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: afTheme.glowColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                          letterSpacing: 2.2,
                          shadows: [
                            Shadow(
                              color: afTheme.glowColor.withOpacity(0.65),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: afTheme.cardElevatedBackground,
                          border: Border.all(
                            color: afTheme.textSecondary.withOpacity(0.4),
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: afTheme.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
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
                    hintText: 'Search network or host...',
                    hintStyle: TextStyle(color: afTheme.textSecondary),
                    suffixIcon: Icon(
                      Icons.search_rounded,
                      color: afTheme.glowColor,
                    ),
                    filled: true,
                    fillColor: afTheme.cardBackground,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(
                        color: afTheme.glowColor.withOpacity(0.55),
                        width: 1.2,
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
              const SizedBox(height: 12),
              // Category filter buttons (الأقسام كـ زر)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: categoryKeys.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final key = categoryKeys[index];
                    final isSelected = _selectedCategory == key;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? afTheme.glowColor
                              : afTheme.cardBackground,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: afTheme.glowColor
                                .withOpacity(isSelected ? 1.0 : 0.45),
                            width: 1.2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: afTheme.glowColor.withOpacity(0.4),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            _categoryLabel(key),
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
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  itemCount: visibleHosts.length,
                  itemBuilder: (context, index) {
                    final host = visibleHosts[index];
                    final isSelected = widget.selectedHost?.name == host.name;
                    return HostCard(
                      host: host,
                      isSelected: isSelected,
                      onTap: () {
                        widget.onSelectHost(host);
                        Navigator.of(context).maybePop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
