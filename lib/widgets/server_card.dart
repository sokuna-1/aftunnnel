import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/server_model.dart';

/// Chamfered/hexagonal server card with glowing border, flag emoji,
/// color-coded ping, protocol badge, and selection checkmark.
class ServerCard extends StatelessWidget {
  const ServerCard({
    super.key,
    required this.server,
    required this.isSelected,
    required this.onTap,
    this.isAutoSelect = false,
  });

  final ServerModel server;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isAutoSelect;

  Color _pingColor(int pingMs) {
    if (pingMs < 100) return AppColors.pingGood;
    if (pingMs <= 200) return AppColors.pingMedium;
    return AppColors.pingBad;
  }

  Color _protocolBadgeColor(String protocol) {
    switch (protocol.toUpperCase()) {
      case 'AUTO':
        return AppColors.badgeAuto;
      case 'OVPN':
        return AppColors.badgeOvpn;
      case 'VLESS':
      case 'V2RAY':
        return AppColors.badgeV2ray;
      case 'UDP':
        return AppColors.badgeUdp;
      case 'SSH':
        return AppColors.badgeSsh;
      default:
        return AppColors.badgeSni;
    }
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final borderColor = isSelected
        ? afTheme.glowColor
        : afTheme.glowColor.withOpacity(0.45);
    final pingMs = server.pingMs ?? 45;
    final protocolLabel =
        isAutoSelect ? 'AUTO' : server.protocol.toUpperCase();
    final badgeColor = _protocolBadgeColor(protocolLabel);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: afTheme.glowColor.withOpacity(isSelected ? 0.35 : 0.14),
              blurRadius: isSelected ? 14 : 8,
              spreadRadius: isSelected ? 1 : 0,
            ),
          ],
        ),
        child: CustomPaint(
          painter: _ChamferedBorderPainter(
            cut: AppDimensions.chamferCut,
            borderColor: borderColor,
            strokeWidth: isSelected ? 2.0 : 1.3,
            fillColor: afTheme.cardBackground,
          ),
          child: ClipPath(
            clipper: _ChamferedClipper(cut: AppDimensions.chamferCut),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: afTheme.cardElevatedBackground,
                      border: Border.all(
                        color: borderColor.withOpacity(0.6),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: isAutoSelect
                          ? Icon(
                              Icons.sync_rounded,
                              color: afTheme.glowColor,
                              size: 22,
                            )
                          : Text(
                              server.flagEmoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          server.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: afTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        if (!isAutoSelect) ...[
                          const SizedBox(height: 3),
                          Text(
                            '${pingMs}ms',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _pingColor(pingMs),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: badgeColor, width: 1.2),
                    ),
                    child: Text(
                      protocolLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isAutoSelect
                            ? afTheme.goldAccent
                            : afTheme.textPrimary,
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
                      color: isSelected
                          ? afTheme.checkmarkColor
                          : Colors.transparent,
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
          ),
        ),
      ),
    );
  }
}

class _ChamferedClipper extends CustomClipper<Path> {
  const _ChamferedClipper({required this.cut});

  final double cut;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - cut)
      ..lineTo(size.width - cut, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ChamferedClipper oldClipper) =>
      oldClipper.cut != cut;
}

class _ChamferedBorderPainter extends CustomPainter {
  const _ChamferedBorderPainter({
    required this.cut,
    required this.borderColor,
    required this.strokeWidth,
    required this.fillColor,
  });

  final double cut;
  final Color borderColor;
  final double strokeWidth;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - cut)
      ..lineTo(size.width - cut, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..lineTo(0, cut)
      ..close();

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _ChamferedBorderPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.fillColor != fillColor;
  }
}
