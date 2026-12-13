import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../services/encryption_service.dart';

/// Settings and Diagnostics screen matching the 5th panel in `ui_reference.png`.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.pingMs,
    required this.speedMbps,
    this.onUpdateConfig,
  });

  final int pingMs;
  final double speedMbps;
  final VoidCallback? onUpdateConfig;

  Future<void> _launchTelegram(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      _showGlassDialog(
        context: context,
        title: AppStrings.appName,
        message: 'Could not open $url',
      );
    }
  }

  void _showGlassDialog({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      pageBuilder: (dialogContext, _, __) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Material(
                  color: afTheme.cardBackground.withOpacity(0.82),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: afTheme.glowColor, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: afTheme.glowColor.withOpacity(0.35),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: afTheme.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: afTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: afTheme.glowColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'OK',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            _buildDiagnosticsCard(context, afTheme, theme),
            const SizedBox(height: 16),
            _buildSettingsCard(context, afTheme, theme, themeProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticsCard(
    BuildContext context,
    AfTunnelTheme afTheme,
    ThemeData theme,
  ) {
    const spots = <FlSpot>[
      FlSpot(0, 12),
      FlSpot(1, 21),
      FlSpot(2, 16),
      FlSpot(3, 28),
      FlSpot(4, 19),
      FlSpot(5, 31),
      FlSpot(6, 25.4),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: afTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: afTheme.glowColor, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: afTheme.glowColor.withOpacity(0.25),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, color: afTheme.glowColor, size: 22),
              const SizedBox(width: 8),
              Text(
                'Diagnostics',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: afTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'PING: ${pingMs}ms',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: afTheme.textPrimary,
              fontFamily: AppDimensions.monoFontFamily,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'SPEED: ${speedMbps.toStringAsFixed(1)} Mbps',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: afTheme.textPrimary,
              fontFamily: AppDimensions.monoFontFamily,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 76,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: afTheme.glowColor,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: afTheme.glowColor.withOpacity(0.18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    AfTunnelTheme afTheme,
    ThemeData theme,
    ThemeProvider themeProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: afTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: afTheme.glowColor, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: afTheme.glowColor.withOpacity(0.25),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.settings_rounded, color: afTheme.glowColor, size: 22),
              const SizedBox(width: 8),
              Text(
                AppStrings.navSettings,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: afTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme: Asta Dark / Yuno Light',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: afTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      themeProvider.isAstaDark
                          ? AppStrings.astaThemeTitle
                          : AppStrings.yunoThemeTitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: afTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: themeProvider.isAstaDark,
                activeColor: afTheme.glowColor,
                onChanged: (value) => themeProvider.setAstaDark(value),
              ),
            ],
          ),
          Divider(color: theme.dividerColor, height: 22),
          _SettingsLinkTile(
            icon: Icons.system_update_alt_rounded,
            title: 'Update Config',
            subtitle: 'Sync encrypted server & host database',
            onTap: () async {
              if (onUpdateConfig != null) {
                onUpdateConfig!();
                return;
              }
              try {
                final updated = await EncryptionService.fetchAndUpdateConfig();
                if (!context.mounted) return;
                _showGlassDialog(
                  context: context,
                  title: 'Config Updated',
                  message:
                      'Synced ${updated.allServers.length} servers and '
                      '${updated.allHosts.length} hosts. Restart app to apply.',
                );
              } catch (e) {
                if (!context.mounted) return;
                _showGlassDialog(
                  context: context,
                  title: 'Update Failed',
                  message: 'Could not reach config server. Using local encrypted config.',
                );
              }
            },
          ),
          const SizedBox(height: 10),
          _SettingsLinkTile(
            icon: Icons.send_rounded,
            title: '${AppStrings.developerHandle} Developer',
            subtitle: AppStrings.developerName,
            onTap: () => _launchTelegram(context, AppStrings.developerUrl),
          ),
          const SizedBox(height: 10),
          _SettingsLinkTile(
            icon: Icons.campaign_rounded,
            title: '${AppStrings.channelHandle} Official Channel',
            subtitle: AppStrings.appName,
            onTap: () => _launchTelegram(context, AppStrings.channelUrl),
          ),
        ],
      ),
    );
  }
}

class _SettingsLinkTile extends StatelessWidget {
  const _SettingsLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: afTheme.glowColor.withOpacity(0.16),
                border: Border.all(
                  color: afTheme.glowColor.withOpacity(0.55),
                ),
              ),
              child: Icon(icon, size: 18, color: afTheme.glowColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: afTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: afTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: afTheme.checkmarkColor,
            ),
          ],
        ),
      ),
    );
  }
}
