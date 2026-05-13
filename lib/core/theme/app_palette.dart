import 'package:flutter/material.dart';

/// Global color palette for the MHPSC app
/// Use these colors throughout the app for consistency
class Palette {
  // ══════════════════════════════════════════════════════════════════════════
  // PRIMARY COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Main brand color - Deep Blue
  static const Color primary = Color(0xFF084C9D);

  /// Lighter shade of primary
  static const Color primaryLight = Color(0xFF3A7BD5);

  /// Darker shade of primary
  static const Color primaryDark = Color(0xFF053672);

  // ══════════════════════════════════════════════════════════════════════════
  // ACCENT / SECONDARY COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Accent color - Vibrant Teal
  static const Color accent = Color(0xFF00BFA6);

  /// Secondary accent - Warm Orange
  static const Color accentOrange = Color(0xFFFF6B35);

  /// Success Green
  static const Color success = Color(0xFF2E7D32);

  /// Warning Amber
  static const Color warning = Color(0xFFF9A825);

  /// Error Red
  static const Color error = Color(0xFFD32F2F);

  /// Info Blue
  static const Color info = Color(0xFF1976D2);

  // ══════════════════════════════════════════════════════════════════════════
  // BACKGROUND COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Main scaffold background - Light grey
  static const Color scaffoldBackground = Color(0xFFF5F7FA);

  /// Dark background for dark theme
  static const Color backgroundDark = Color(0xFF121212);

  /// Card background - Pure white
  static const Color cardBackground = Color(0xFFFFFFFF);

  /// Dark card background
  static const Color cardBackgroundDark = Color(0xFF1E1E1E);

  // ══════════════════════════════════════════════════════════════════════════
  // TEXT COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Primary text - Dark
  static const Color textPrimary = Color(0xFF1A1A2E);

  /// Secondary text - Grey
  static const Color textSecondary = Color(0xFF6B7280);

  /// Muted text
  static const Color textMuted = Color(0xFF9CA3AF);

  /// Light text (for dark backgrounds)
  static const Color textLight = Color(0xFFFFFFFF);

  /// Subtitle text
  static const Color subtitleText = Color(0xFFA7A7A7);

  // ══════════════════════════════════════════════════════════════════════════
  // SURFACE & BORDER COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Border color - Light
  static const Color border = Color(0xFFE5E7EB);

  /// Border color - Dark theme
  static const Color borderDark = Color(0xFF343343);

  /// Divider color
  static const Color divider = Color(0xFFE0E0E0);

  /// Shadow color
  static const Color shadow = Color(0x1A000000);

  // ══════════════════════════════════════════════════════════════════════════
  // GRADIENT COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Primary gradient start
  static const Color gradientStart = Color(0xFF084C9D);

  /// Primary gradient end
  static const Color gradientEnd = Color(0xFF3A7BD5);

  /// Accent gradient start
  static const Color gradientAccentStart = Color(0xFF00BFA6);

  /// Accent gradient end
  static const Color gradientAccentEnd = Color(0xFF00E5CC);

  // ══════════════════════════════════════════════════════════════════════════
  // FEATURE-SPECIFIC COLORS
  // ══════════════════════════════════════════════════════════════════════════

  /// Sites card color
  static const Color sitesColor = Color(0xFF2E7D32);

  /// Site visits card color
  static const Color siteVisitsColor = Color(0xFF7B1FA2);

  /// Notification color
  static const Color notificationColor = Color(0xFF1976D2);

  /// Inspection color
  static const Color inspectionColor = Color(0xFF388E3C);

  /// Milestone color
  static const Color milestoneColor = Color(0xFF084C9D);

  /// Update color
  static const Color updateColor = Color(0xFFFF8F00);

  // ══════════════════════════════════════════════════════════════════════════
  // LEGACY SUPPORT (from original palette)
  // ══════════════════════════════════════════════════════════════════════════

  static const Color cardColor = Color.fromRGBO(30, 30, 30, 1);
  static const Color inactiveBottomBarItemColor = Color(0xFFABABAB);
  static const Color backgroundColor = Color.fromRGBO(18, 18, 18, 1);
  static const Color gradient1 = Color(0xFF084C9D);
  static const Color borderColor = Color.fromRGBO(52, 51, 67, 1);
  static const Color whiteColor = Colors.white;
  static const Color blackColor = Colors.black;
  static const Color greyColor = Colors.grey;
  static const Color errorColor = Colors.redAccent;
  static const Color transparentColor = Colors.transparent;
  static const Color inactiveSeekColor = Colors.white38;

  // ══════════════════════════════════════════════════════════════════════════
  // GRADIENT DEFINITIONS
  // ══════════════════════════════════════════════════════════════════════════

  /// Primary gradient for cards and headers
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Accent gradient for highlights
  static const LinearGradient accentGradient = LinearGradient(
    colors: [gradientAccentStart, gradientAccentEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Subtle background gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF5F7FA), Color(0xFFE8EDF5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ══════════════════════════════════════════════════════════════════════════
  // BOX SHADOW DEFINITIONS
  // ══════════════════════════════════════════════════════════════════════════

  /// Standard card shadow
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: shadow,
      blurRadius: 12,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  /// Elevated shadow for floating elements
  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: shadow,
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
}
