import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme_provider.dart';
import '../services/log_service.dart';

/// Pitch-black monospace terminal displaying redacted live connection logs,
/// matching the 5th panel of `assets/images/ui_reference.png`.
class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  bool _copied = false;

  Future<void> _copyLogs(LogService logService) async {
    await Clipboard.setData(ClipboardData(text: logService.exportAll()));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);
    final logService = context.watch<LogService>();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    color: afTheme.glowColor,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Live Connection Logs',
                    style: theme.textTheme.titleLarge?.copyWith(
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
                    child: _TerminalActionButton(
                      icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                      label: _copied ? 'COPIED' : 'COPY',
                      onTap: () => _copyLogs(logService),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TerminalActionButton(
                      icon: Icons.delete_outline_rounded,
                      label: 'CLEAR',
                      onTap: logService.clear,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: afTheme.terminalBackground,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.cardRadius,
                    ),
                    border: Border.all(
                      color: afTheme.terminalBorder,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: afTheme.glowColor.withOpacity(0.25),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    itemCount: logService.entries.length,
                    itemBuilder: (context, index) {
                      final line = logService.entries[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          line,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: afTheme.checkmarkColor,
                            fontFamily: AppDimensions.monoFontFamily,
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TerminalActionButton extends StatelessWidget {
  const _TerminalActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final afTheme = AfTunnelTheme.of(context);
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: afTheme.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: afTheme.glowColor, width: 1.3),
          boxShadow: [
            BoxShadow(
              color: afTheme.glowColor.withOpacity(0.2),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: afTheme.glowColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: afTheme.textPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
