import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';

enum ConnectionStatus { disconnected, connecting, connected }

/// 200x200 circular neon-glowing power button matching `ui_reference.png`.
class ConnectButton extends StatefulWidget {
  const ConnectButton({
    super.key,
    required this.status,
    required this.onTap,
  });

  final ConnectionStatus status;
  final VoidCallback onTap;

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String get _statusText {
    switch (widget.status) {
      case ConnectionStatus.connected:
        return AppStrings.statusConnected;
      case ConnectionStatus.connecting:
        return AppStrings.statusConnecting;
      case ConnectionStatus.disconnected:
        return AppStrings.statusDisconnected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final isConnected = widget.status == ConnectionStatus.connected;
    final isConnecting = widget.status == ConnectionStatus.connecting;
    final activeColor = afTheme.glowColor;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final glowIntensity = (isConnected || isConnecting)
              ? _pulseAnimation.value
              : 0.45;
          return SizedBox(
            width: AppDimensions.connectButtonSize,
            height: AppDimensions.connectButtonSize + 18,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: AppDimensions.connectButtonSize,
                  height: AppDimensions.connectButtonSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: afTheme.cardBackground,
                    border: Border.all(
                      color: activeColor,
                      width: isConnected ? 3.5 : 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: activeColor.withOpacity(0.55 * glowIntensity),
                        blurRadius: isConnected ? 34 : 22,
                        spreadRadius: isConnected ? 6 : 2,
                      ),
                      BoxShadow(
                        color: activeColor.withOpacity(0.25 * glowIntensity),
                        blurRadius: 56,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: AppDimensions.connectButtonSize - 32,
                      height: AppDimensions.connectButtonSize - 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            activeColor.withOpacity(isConnected ? 0.35 : 0.14),
                            afTheme.cardBackground,
                          ],
                        ),
                        border: Border.all(
                          color: activeColor.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: isConnecting
                            ? SizedBox(
                                width: 64,
                                height: 64,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    activeColor,
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.power_settings_new_rounded,
                                size: 84,
                                color: isConnected
                                    ? theme.colorScheme.onPrimary
                                    : activeColor,
                                shadows: [
                                  Shadow(
                                    color: activeColor,
                                    blurRadius: 18,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isConnected
                          ? activeColor
                          : afTheme.cardElevatedBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: activeColor,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: activeColor.withOpacity(0.55),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Text(
                      _statusText,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isConnected
                            ? theme.colorScheme.onPrimary
                            : afTheme.textPrimary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
