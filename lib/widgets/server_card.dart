import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../models/server_model.dart';

/// Cyberpunk mecha-framed server card with top/bottom armor accents,
/// chamfered corners, signal strength bars, protocol badge, and checkmark.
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

  int _signalBars(int pingMs) {
    if (pingMs < 75) return 4;
    if (pingMs < 120) return 3;
    if (pingMs < 200) return 2;
    return 1;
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
    final pingMs = server.pingMs ?? 45;
    final pingColor = _pingColor(pingMs);
    final protocolLabel =
        isAutoSelect ? 'AUTO' : server.protocol.toUpperCase();
    final badgeColor = _protocolBadgeColor(protocolLabel);
    final accent = afTheme.glowColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: accent.withOpacity(isSelected ? 0.42 : 0.16),
              blurRadius: isSelected ? 18 : 10,
              spreadRadius: isSelected ? 1 : 0,
            ),
          ],
        ),
        child: CustomPaint(
          painter: _CyberFramePainter(
            accentColor: accent,
            fillColor: afTheme.cardBackground,
            isSelected: isSelected,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                if (isAutoSelect)
                  Container(
                    width: 44,
                    height: 36,
                    decoration: BoxDecoration(
                      color: afTheme.cardElevatedBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: accent.withOpacity(0.65),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.public_rounded,
                        color: accent,
                        size: 24,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 44,
                    height: 32,
                    decoration: BoxDecoration(
                      color: afTheme.cardElevatedBackground,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: afTheme.textSecondary.withOpacity(0.28),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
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
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: 0.4,
                        ),
                      ),
                      if (!isAutoSelect) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.sensors_rounded,
                              size: 14,
                              color: accent.withOpacity(0.9),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${pingMs}ms',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: pingColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: badgeColor, width: 1.2),
                          ),
                          child: Text(
                            protocolLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isAutoSelect
                                  ? afTheme.goldAccent
                                  : afTheme.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        if (!isAutoSelect) ...[
                          const SizedBox(width: 6),
                          _SignalBars(
                            activeBars: _signalBars(pingMs),
                            activeColor: pingColor,
                            inactiveColor:
                                afTheme.textSecondary.withOpacity(0.28),
                          ),
                        ],
                      ],
                    ),
                    if (!isAutoSelect) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${pingMs}ms',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: pingColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            isSelected
                                ? Icons.check_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: isSelected ? 18 : 15,
                            color: isSelected
                                ? afTheme.checkmarkColor
                                : afTheme.textSecondary.withOpacity(0.45),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignalBars extends StatelessWidget {
  const _SignalBars({
    required this.activeBars,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int activeBars;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(4, (index) {
        final barHeight = 5.0 + (index * 3.0);
        final isActive = index < activeBars;
        return Container(
          width: 3,
          height: barHeight,
          margin: const EdgeInsets.only(left: 1.5),
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(1.5),
          ),
        );
      }),
    );
  }
}

/// Draws the cyberpunk mecha frame with chamfered corners and glowing
/// top/bottom armor brackets matching the reference UI.
class _CyberFramePainter extends CustomPainter {
  const _CyberFramePainter({
    required this.accentColor,
    required this.fillColor,
    required this.isSelected,
  });

  final Color accentColor;
  final Color fillColor;
  final bool isSelected;

  @override
  void paint(Canvas canvas, Size size) {
    const cut = 11.0;
    final w = size.width;
    final h = size.height;

    final outerPath = Path()
      ..moveTo(cut, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, cut)
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)
      ..lineTo(cut, h)
      ..lineTo(0, h - cut)
      ..lineTo(0, cut)
      ..close();

    // Dark metallic background fill
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(fillColor, accentColor, isSelected ? 0.14 : 0.06) ??
              fillColor,
          fillColor,
          Color.lerp(fillColor, accentColor, isSelected ? 0.12 : 0.04) ??
              fillColor,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(outerPath, fillPaint);

    // Subtle outer border
    final borderPaint = Paint()
      ..color = accentColor.withOpacity(isSelected ? 0.95 : 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 1.8 : 1.1;
    canvas.drawPath(outerPath, borderPaint);

    // Top & bottom glowing mecha armor bars
    final barPaint = Paint()
      ..color = accentColor.withOpacity(isSelected ? 0.95 : 0.72)
      ..style = PaintingStyle.fill;

    final barStart = w * 0.24;
    final barEnd = w * 0.76;

    final topBar = Path()
      ..moveTo(barStart, 0)
      ..lineTo(barEnd, 0)
      ..lineTo(barEnd - 10, 4.5)
      ..lineTo(barStart + 10, 4.5)
      ..close();
    canvas.drawPath(topBar, barPaint);

    final bottomBar = Path()
      ..moveTo(barStart, h)
      ..lineTo(barEnd, h)
      ..lineTo(barEnd - 10, h - 4.5)
      ..lineTo(barStart + 10, h - 4.5)
      ..close();
    canvas.drawPath(bottomBar, barPaint);

    // Inner recessed line accents
    final innerLinePaint = Paint()
      ..color = accentColor.withOpacity(isSelected ? 0.45 : 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final inset = 4.0;
    final innerPath = Path()
      ..moveTo(cut + inset, inset)
      ..lineTo(w - cut - inset, inset)
      ..lineTo(w - inset, cut + inset)
      ..lineTo(w - inset, h - cut - inset)
      ..lineTo(w - cut - inset, h - inset)
      ..lineTo(cut + inset, h - inset)
      ..lineTo(inset, h - cut - inset)
      ..lineTo(inset, cut + inset)
      ..close();
    canvas.drawPath(innerPath, innerLinePaint);
  }

  @override
  bool shouldRepaint(covariant _CyberFramePainter oldDelegate) {
    return oldDelegate.accentColor != accentColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.isSelected != isSelected;
  }
}
