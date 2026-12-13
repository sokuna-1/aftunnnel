import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/host_model.dart';

/// Host selection card displaying provider badge, host name, protocol badge,
/// and green checkmark matching `ui_reference.png`.
class HostCard extends StatelessWidget {
  const HostCard({
    super.key,
    required this.host,
    required this.isSelected,
    required this.onTap,
  });

  final HostModel host;
  final bool isSelected;
  final VoidCallback onTap;

  Color _typeBadgeColor(String type) {
    switch (type.toUpperCase()) {
      case 'SNI':
        return AppColors.badgeSni;
      case 'WS':
        return AppColors.badgeWs;
      case 'V2RAY':
      case 'VLESS':
      case 'VMESS':
        return AppColors.badgeV2ray;
      case 'TLS':
        return AppColors.badgeTls;
      case 'TROJAN':
        return AppColors.badgeTrojan;
      case 'PAYLOAD':
        return AppColors.badgeOvpn;
      case 'SS':
        return AppColors.badgeUdp;
      default:
        return AppColors.badgeSni;
    }
  }

  String _providerCode(HostModel host) {
    final lower = '${host.category} ${host.name}'.toLowerCase();
    if (lower.contains('etisalat')) return 'e&';
    if (lower.contains('vodafone')) return 'VF';
    if (lower.contains('we ') || lower.contains('we_')) return 'WE';
    if (lower.contains('orange')) return 'OR';
    if (lower.contains('esim')) return 'SIM';
    return 'NET';
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final borderColor = isSelected
        ? afTheme.glowColor
        : afTheme.glowColor.withOpacity(0.45);
    final badgeColor = _typeBadgeColor(host.badgeLabel);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: afTheme.cardBackground,
          borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: afTheme.glowColor.withOpacity(isSelected ? 0.35 : 0.14),
              blurRadius: isSelected ? 14 : 8,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: badgeColor.withOpacity(0.22),
                border: Border.all(color: badgeColor, width: 1.5),
              ),
              child: Center(
                child: Text(
                  _providerCode(host),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: afTheme.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    host.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: afTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    host.categoryTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: afTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.22),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: badgeColor, width: 1.2),
              ),
              child: Text(
                host.badgeLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: afTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isSelected ? afTheme.checkmarkColor : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? afTheme.checkmarkColor
                      : afTheme.textSecondary.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: theme.colorScheme.onPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
