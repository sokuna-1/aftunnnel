import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/storage.dart';
import '../core/theme_provider.dart';
import '../models/host_model.dart';
import '../models/server_model.dart';
import '../services/encryption_service.dart';
import '../services/log_service.dart';
import 'home_screen.dart';

/// Decrypts `assets/data.enc` on startup and transitions into [HomeScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      final config = await EncryptionService.loadAndParseConfig();
      if (mounted) {
        context.read<LogService>().registerConfig(config);
      }
      final savedServerName = await AppStorage.loadSelectedServerName();
      final savedHostName = await AppStorage.loadSelectedHostName();

      ServerModel? initialServer;
      if (savedServerName != null) {
        for (final s in config.allServers) {
          if (s.name == savedServerName) {
            initialServer = s;
            break;
          }
        }
      }

      HostModel? initialHost;
      if (savedHostName != null) {
        for (final h in config.allHosts) {
          if (h.name == savedHostName) {
            initialHost = h;
            break;
          }
        }
      }

      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(
            config: config,
            initialServer: initialServer,
            initialHost: initialHost,
          ),
        ),
      );
    } catch (e) {
      debugPrint('SplashScreen initialization failed: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to decrypt configuration.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: afTheme.headerGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: afTheme.cardBackground,
                border: Border.all(color: afTheme.glowColor, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: afTheme.glowColor.withOpacity(0.55),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                Icons.shield_moon_rounded,
                size: 56,
                color: afTheme.glowColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.appName,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: afTheme.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.appSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: afTheme.goldAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 34),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(afTheme.glowColor),
              ),
          ],
        ),
      ),
    );
  }
}
