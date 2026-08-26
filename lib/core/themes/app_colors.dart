import 'package:flutter/material.dart';

/// App color definitions
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF6200EE);
  static const Color primaryDark = Color(0xFF3700B3);
  static const Color primaryLight = Color(0xFFBB86FC);

  // Secondary Colors
  static const Color secondary = Color(0xFF03DAC6);
  static const Color secondaryDark = Color(0xFF018786);
  static const Color secondaryLight = Color(0xFF66FFF9);

  // Accent Colors
  static const Color accent = Color(0xFFFF6B6B);
  static const Color accentDark = Color(0xFFE63946);
  static const Color accentLight = Color(0xFFFFB3BA);

  // Background Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB3B3B3);

  // Error & Success Colors
  static const Color error = Color(0xFFB00020);
  static const Color errorDark = Color(0xFFCF6679);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Brand Colors (from designs)
  static const Color brandRed = Color(0xFFCF2027); // Secondary/Red from designs
  static const Color lightBlack = Color(0xFF303030); // Light black from designs
  static const Color promotionGreen = Color(0xFF00B545); // Promotion CTA green
  static const Color brandBlue = Color(0xFF0077B6); // Misc favorites accent
  // static const Color dashboardPink = Color(0xFFFF467E);
  // static const Color dashboardOrange = Color(0xFFFF9557);
  static const Color dashboardPink = Color(0xFF51A2FF);
  static const Color dashboardOrange = Color(0xFFAD46FF);
  static const Color dashboardHighlightYellow = Color(0xFFFFCE00);
  static const Color socialPrimaryAction = Color(0xFFF9246B);

  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFF424242);
  static const Color borderDark1 = Color(0xFF101010);

  // Divider Colors
  static const Color divider = Color(0xFFBDBDBD);
  static const Color dividerDark = Color(0xFF616161);

  // Social Create/Camera Screen Colors
  static const Color cameraBackground = Color(0xFF111111);
  static const Color cameraSemiTransparentWhite = Color(
    0x33FFFFFF,
  ); // #FFFFFF20
  static const Color cameraSemiTransparentWhite23 = Color(
    0x3BFFFFFF,
  ); // rgba(255,255,255,0.23)
  static const Color cameraRecordGradientStart = Color(0xFFFF6B6B); // Coral
  static const Color cameraRecordGradientEnd = Color(0xFFFF8A80); // Pink
  static const Color cameraGridLine = Color(
    0x80FFFFFF,
  ); // White with 0.5 opacity
  static const Color cameraModeSelected = Color(
    0xD4696969,
  ); // rgba(105,105,105,0.83)
  static const Color cameraModeUnselected = Color(0xFF2A2623);
  static const Color cameraMusicPillBg = Color(
    0xDB2A2623,
  ); // rgba(42,38,35,0.86)

  // Settings pages background (near-black at 10% opacity)
  static final Color settingsPageBackground = const Color(
    0xFF111111,
  ).withValues(alpha: 0.1);

  // Opaque equivalent of settingsPageBackground, for use as a Scaffold's
  // backgroundColor. Scaffold paints backgroundColor literally, so the
  // translucent settingsPageBackground let the previous route show through
  // during the page-transition animation (visible as a grey flash from the
  // app's default scaffoldBackgroundColor). Blending it onto black up front
  // gives the same near-black look but fully opaque.
  static final Color settingsPageBackgroundOpaque = Color.alphaBlend(
    settingsPageBackground,
    Colors.black,
  );

  // Inbox / Social notifications (Figma Social-Media-With-Changes)
  static const Color inboxCardBackground = Color(0xFF262626);
  static const Color inboxPrimaryAction = Color(
    0xFF8A2BE2,
  ); // BlueViolet - Follow Back, Remix, CTA
  static const Color inboxFollowingBg = Color(
    0xFF6A1A9A,
  ); // Darker purple - Following state
  static const Color inboxAvatarBackground = Color(0xFFE0E0E0);

  // Report / Confirmation CTA Gradient
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2D7FE8), // Blue
      Color(0xFF8A4FD3), // Purple
      Color(0xFFE81278), // Pink
    ],
  );

  // Report Section Colors
  static const Color reportCardBg = Color(0xFF111111);
  static const Color reportInfoCardBg = Color(0xFF071D4A);
  static const Color reportFieldBg = Color(0xFF353536);
  static const Color reportDivider = Color(0xFF2A2A2A);
  static const Color reportStatusGold = Color(0xFFFFC94D);
  static const Color reportErrorBg = Color(0xFF2A1215);
  static const Color reportErrorBorder = Color(0xFFB3261E);
  static const Color reportErrorText = Color(0xFFF2B8B5);
  static const Color reportTimelineLine = Color(0xFF2E2E2E);
  static const Color reportSwitchInactive = Color(0xFF3A3A3C);

  // Shared UI Colors
  static const Color skeletonBase = Color(0xFF1A1A1A);
  static const Color skeletonHighlight = Color(0xFF262626);
  static const Color textMuted = Color(0xFF9B9B9B);
  static const Color textTertiary = Color(0xFF333333);

  // Text Colors (reusable)
  static const Color textColor = Color(0xFFFFFFFF);
  static const Color textHint = Color(0x61FFFFFF); // white38
  static const Color textFaint = Color(0x80FFFFFF); // white50
  static const Color textSubtle = Color(0x8AFFFFFF); // white54
  static const Color textSecondary = Color(0xB3FFFFFF); // white70
  static const Color textOnDark = Color(0xA6FFFFFF); // white65

  // Background Colors (reusable)
  static const Color backgroundBlack = Color(0xFF000000);
  static const Color cardDark = Color(0xFF111111);
  static const Color surfaceDark1 = Color(0xFF171717);
  static const Color fieldDark = Color(0xFF353536);
  static const Color toggleInactive = Color(0xFF4F4F4F);
  static const Color toggleBg = Color(0xFF38383A);

  // Status Colors
  static const Color onlineGreen = Color(0xFF43B049);
  static const Color offlineGray = Color(0xFF8E8E93);
  static const Color errorRed = Color(0xFFFF0000);

  // Divider Colors
  static const Color dividerLight = Color(0x1AFFFFFF); // white10
}
