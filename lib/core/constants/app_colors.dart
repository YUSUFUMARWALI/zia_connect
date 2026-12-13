import 'package:flutter/material.dart';

/// Central brand palette for ZIA Connect.
///
/// Do not hardcode colours in widgets. Use this class or [Theme.of].
class AppColors {
  AppColors._();

  // Emerald brand.
  static const Color primaryGreen = Color(0xFF0B6B43);
  static const Color primary = Color(0xFF0B6B43);
  static const Color primaryLight = Color(0xFF2E8B5F);
  static const Color primaryDark = Color(0xFF064D30);

  // Warm gold accent.
  static const Color gold = Color(0xFFC8A44A);
  static const Color goldLight = Color(0xFFE6CB86);
  static const Color goldDark = Color(0xFF9C7C2A);

  // Reading surfaces.
  static const Color white = Color(0xFFFFFFFF);
  static const Color ivory = Color(0xFFFCFAF5);
  static const Color background = Color(0xFFF6F7F4);
  static const Color lightBackground = Color(0xFFF6F7F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Professional navy for headers and dark surfaces.
  static const Color navy = Color(0xFF0E2233);
  static const Color navyLight = Color(0xFF1B3648);
  static const Color darkBackground = Color(0xFF0B1116);
  static const Color darkSurface = Color(0xFF141C22);
  static const Color darkCard = Color(0xFF1B252C);

  // Text.
  static const Color textPrimary = Color(0xFF14202A);
  static const Color textSecondary = Color(0xFF5B6B77);
  static const Color textLight = Color(0xFF8B9AA5);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color darkTextPrimary = Color(0xFFF2F5F7);
  static const Color darkTextSecondary = Color(0xFFB3C0C9);

  // Feedback.
  static const Color success = Color(0xFF1E8E5A);
  static const Color warning = Color(0xFFB77A00);
  static const Color error = Color(0xFFC0392B);
  static const Color info = Color(0xFF2C6E9B);

  // Flight status.
  static const Color onTime = Color(0xFF1E8E5A);
  static const Color boarding = Color(0xFF2C6E9B);
  static const Color delayed = Color(0xFFB77A00);
  static const Color landed = Color(0xFF5B6B77);
  static const Color cancelled = Color(0xFFC0392B);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryLight],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldDark, gold, goldLight],
  );

  static const LinearGradient bannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, primaryDark],
  );
}
