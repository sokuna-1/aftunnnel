import 'package:flutter/material.dart';

/// Application-wide strings, asset paths, and storage keys for AF TUNNEL.
class AppStrings {
  AppStrings._();

  static const String appName = 'AF TUNNEL';
  static const String appTagline = 'Fast • Secure • Anonymous';
  static const String appSubtitle = 'Black Clover Inspired VPN';

  static const String developerName = 'ASTA';
  static const String developerHandle = '@ASTAAKG';
  static const String developerUrl = 'https://t.me/ASTAAKG';
  static const String channelHandle = '@AFTUUNNEL';
  static const String channelUrl = 'https://t.me/AFTUUNNEL';

  static const String astaModeLabel = 'Anti-Magic';
  static const String yunoModeLabel = 'Wind Magic';
  static const String astaThemeTitle = 'Asta Dark (Anti-Magic)';
  static const String yunoThemeTitle = 'Yuno Light (Wind Magic)';

  static const String astaHeroAsset = 'assets/images/asta_hero.png';
  static const String yunoHeroAsset = 'assets/images/yuno_hero.png';
  static const String uiReferenceAsset = 'assets/images/ui_reference.png';
  static const String encryptedDataAsset = 'assets/data.enc';
  static const String defaultBackendUrl = 'https://af-tunnel-backend-production-d4f4d656.up.railway.app';

  static const String themeStorageKey = 'af_tunnel_is_asta_dark';
  static const String selectedServerStorageKey = 'af_tunnel_selected_server';
  static const String selectedHostStorageKey = 'af_tunnel_selected_host';

  static const String navHome = 'Home';
  static const String navServers = 'Servers';
  static const String navLogs = 'Logs';
  static const String navSettings = 'Settings';

  static const String statusConnected = 'CONNECTED';
  static const String statusConnecting = 'CONNECTING...';
  static const String statusDisconnected = 'DISCONNECTED';
}

/// Exact color palette replicated from assets/images/ui_reference.png.
class AppColors {
  AppColors._();

  // Asta Dark Mode (Default)
  static const Color astaBackground = Color(0xFF0A0A0A);
  static const Color astaCard = Color(0xFF141414);
  static const Color astaCardElevated = Color(0xFF1C1C1C);
  static const Color astaRed = Color(0xFFFF0000);
  static const Color astaRedGlow = Color(0xFFFF2A2A);
  static const Color astaTextPrimary = Color(0xFFFFFFFF);
  static const Color astaTextSecondary = Color(0xFFA0A0A0);
  static const Color astaHeaderStart = Color(0xFF4A0000);
  static const Color astaHeaderEnd = Color(0xFF0A0A0A);

  // Yuno Light Mode
  static const Color yunoBackground = Color(0xFFF0F8FF);
  static const Color yunoCard = Color(0xFFFFFFFF);
  static const Color yunoCardElevated = Color(0xFFE6F4EA);
  static const Color yunoWindGreen = Color(0xFF00FF7F);
  static const Color yunoWindGreenDeep = Color(0xFF00C853);
  static const Color yunoTextPrimary = Color(0xFF1A2A6C);
  static const Color yunoTextSecondary = Color(0xFF4A5B8C);
  static const Color yunoHeaderStart = Color(0xFF00C853);
  static const Color yunoHeaderEnd = Color(0xFFF0F8FF);

  // Shared Accents & Semantic Colors
  static const Color goldAccent = Color(0xFFFFD700);
  static const Color terminalBlack = Color(0xFF000000);
  static const Color checkmarkGreen = Color(0xFF00E676);

  // Ping Indicators
  static const Color pingGood = Color(0xFF00FF7F);
  static const Color pingMedium = Color(0xFFFFD700);
  static const Color pingBad = Color(0xFFFF0000);

  // Protocol Badges
  static const Color badgeAuto = Color(0xFFFFD700);
  static const Color badgeOvpn = Color(0xFFFF0000);
  static const Color badgeV2ray = Color(0xFF1E90FF);
  static const Color badgeUdp = Color(0xFF8A2BE2);
  static const Color badgeSni = Color(0xFF007BFF);
  static const Color badgeWs = Color(0xFF7B2CBF);
  static const Color badgeTls = Color(0xFF00B4D8);
  static const Color badgeSsh = Color(0xFF00BFA5);
  static const Color badgeTrojan = Color(0xFFFF6D00);
}

/// Layout dimensions and typography constants.
class AppDimensions {
  AppDimensions._();

  static const double connectButtonSize = 200.0;
  static const double cardRadius = 14.0;
  static const double chamferCut = 12.0;
  static const String monoFontFamily = 'monospace';
}
