import 'package:flutter/material.dart';

/// Deep teal / graphite palette for OptionScope.
abstract final class AppColors {
  static const Color teal = Color(0xFF0F766E);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color tealMuted = Color(0xFF5EEAD4);
  static const Color tealSoft = Color(0xFFCCFBF1);

  static const Color graphite = Color(0xFF0E1116);
  static const Color graphiteElevated = Color(0xFF171B22);
  static const Color slate = Color(0xFF2A303C);
  static const Color slateSoft = Color(0xFF3A4252);

  static const Color lightSurface = Color(0xFFF2F5F5);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightMuted = Color(0xFFE8EEEE);

  static const Color bullish = Color(0xFF059669);
  static const Color bullishSoft = Color(0xFFD1FAE5);
  static const Color bearish = Color(0xFFDC2626);
  static const Color bearishSoft = Color(0xFFFEE2E2);
  static const Color neutral = Color(0xFF64748B);
  static const Color warning = Color(0xFFD97706);

  static const Color callAccent = Color(0xFF0D9488);
  static const Color putAccent = Color(0xFF7C3AED);
}

abstract final class Accents {
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color darkBorder = Color(0xFF2A3140);
}

/// 8dp spacing scale.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;

  static const EdgeInsets screen = EdgeInsets.fromLTRB(16, 8, 16, 24);
  static const EdgeInsets screenWide = EdgeInsets.fromLTRB(16, 12, 16, 32);
  static const EdgeInsets card = EdgeInsets.all(16);
  static const EdgeInsets cardCompact = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 12,
  );
}

/// Consistent corner radii across the app.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static BorderRadius get card => BorderRadius.circular(lg);
  static BorderRadius get control => BorderRadius.circular(md);
  static BorderRadius get chip => BorderRadius.circular(sm);
  static BorderRadius get sheet => BorderRadius.circular(xl);
}
