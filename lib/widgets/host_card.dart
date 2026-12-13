import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/host_model.dart';

/// Cyberpunk host card featuring an overlapping top-right protocol badge tab,
/// Arabic subtitle description, branded carrier logo tile, and green checkmark.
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

  String _arabicSubtitle(HostModel host) {
    final lower = '${host.category} ${host.name}'.toLowerCase();
    if (lower.contains('we ') || host.category == 'vodafone_router') {
      return 'رفع سرعة راوتر وي';
    }
    if (lower.contains('etisalat_router') ||
        (lower.contains('etisalat') && lower.contains('router'))) {
      return 'دعم وتسريع راوتر اتصالات';
    }
    if (lower.contains('etisalat')) {
      return 'دعم جميع المنصات واتصالات';
    }
    if (lower.contains('vodafone')) {
      return 'باقات فليكس والإنترنت اليومي';
    }
    if (lower.contains('orange') && lower.contains('router')) {
      return 'تسريع واستقرار راوتر أورنج';
    }
    if (lower.contains('orange')) {
      return 'واتساب وتليجرام وفيسبوك';
    }
    if (lower.contains('esim')) {
      return 'شرائح الإنترنت العالمية eSIM';
    }
    return 'سيرفرات دولية فائقة السرعة';
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final borderColor =
        isSelected ? afTheme.glowColor : afTheme.glowColor.withOpacity(0.5);
    final badgeColor = _typeBadgeColor(host.badgeLabel);

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 14, 14),
              decoration: BoxDecoration(
                color: afTheme.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 2.0 : 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: afTheme.glowColor
                        .withOpacity(isSelected ? 0.35 : 0.14),
                    blurRadius: isSelected ? 16 : 9,
                  ),
                ],
              ),
              child: Row(
                children: [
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
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _arabicSubtitle(host),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: afTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _CarrierLogoTile(host: host),
                  const SizedBox(width: 12),
                  Icon(
                    isSelected
                        ? Icons.check_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: isSelected ? 24 : 20,
                    color: isSelected
                        ? afTheme.checkmarkColor
                        : afTheme.textSecondary.withOpacity(0.45),
                  ),
                ],
              ),
            ),
            // Overlapping cyberpunk protocol tab anchored top-right
            Positioned(
              top: -11,
              right: 14,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: afTheme.cardElevatedBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: badgeColor, width: 1.4),
                  boxShadow: [
                    BoxShadow(
                      color: badgeColor.withOpacity(0.45),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  host.badgeLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: afTheme.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 10.5,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Branded carrier logo tile replicating WE, Etisalat, Vodafone, Orange, eSIM,
/// and International logos cleanly with vector styling.
class _CarrierLogoTile extends StatelessWidget {
  const _CarrierLogoTile({required this.host});

  final HostModel host;

  @override
  Widget build(BuildContext context) {
    final lower = '${host.category} ${host.name}'.toLowerCase();

    if (lower.contains('we ') || host.category == 'vodafone_router') {
      return _tile(
        bg: const Color(0xFF1A0826),
        border: const Color(0xFF9C27B0),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt_rounded, color: Color(0xFFD500F9), size: 22),
            Text(
              'we',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                height: 0.9,
              ),
            ),
          ],
        ),
      );
    }

    if (lower.contains('etisalat')) {
      return _tile(
        bg: const Color(0xFF121A12),
        border: const Color(0xFF76B900),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.change_history_rounded,
                color: Color(0xFF8CD600), size: 24),
            Text(
              'etisalat',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 9,
                height: 0.95,
              ),
            ),
          ],
        ),
      );
    }

    if (lower.contains('vodafone')) {
      return _tile(
        bg: const Color(0xFF210707),
        border: const Color(0xFFE60000),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFE60000),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '6',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 1),
            const Text(
              'vodafone',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 8.5,
              ),
            ),
          ],
        ),
      );
    }

    if (lower.contains('orange')) {
      return _tile(
        bg: const Color(0xFFFF6600),
        border: const Color(0xFFFF8833),
        child: const Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: 5),
            child: Text(
              'orange',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 10.5,
              ),
            ),
          ),
        ),
      );
    }

    if (lower.contains('esim')) {
      return _tile(
        bg: const Color(0xFF0A1D29),
        border: const Color(0xFF00B4D8),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sim_card_rounded, color: Color(0xFF00E5FF), size: 22),
            Text(
              'eSIM',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      );
    }

    return _tile(
      bg: const Color(0xFF151922),
      border: const Color(0xFF4FC3F7),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.public_rounded, color: Color(0xFF4FC3F7), size: 22),
          Text(
            'INTL',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required Color bg,
    required Color border,
    required Widget child,
  }) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withOpacity(0.85), width: 1.3),
        boxShadow: [
          BoxShadow(color: border.withOpacity(0.28), blurRadius: 8),
        ],
      ),
      child: child,
    );
  }
}
