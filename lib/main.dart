import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/theme_provider.dart';
import 'screens/splash_screen.dart';
import 'services/log_service.dart';
import 'services/v2ray_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LogService()),
        ChangeNotifierProvider(create: (_) => V2RayService()),
      ],
      child: const AfTunnelApp(),
    ),
  );
}

class AfTunnelApp extends StatelessWidget {
  const AfTunnelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeProvider.yunoLightTheme,
      darkTheme: ThemeProvider.astaDarkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashScreen(),
    );
  }
}
