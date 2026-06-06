import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FleetPalette {
  FleetPalette._();

  static const Color blue900 = Color(0xFF0B3478);
  static const Color blue800 = Color(0xFF11479B);
  static const Color blue700 = Color(0xFF1859D0);
  static const Color blue500 = Color(0xFF2F86FF);
  static const Color blue100 = Color(0xFFEAF2FF);

  static const Color white = Color(0xFFFFFFFF);
  static const Color snow = Color(0xFFF7F9FE);
  static const Color panel = Color(0xFFF4F7FF);
  static const Color line = Color(0xFFE2E9F6);

  static const Color ink = Color(0xFF182B4D);
  static const Color muted = Color(0xFF6F7D98);
  static const Color soft = Color(0xFF9AA6BA);

  static const Color success = Color(0xFF43A54E);
  static const Color successSoft = Color(0xFFEAF8EC);
  static const Color orange = Color(0xFFFF7A00);
  static const Color orangeSoft = Color(0xFFFFF3E4);
  static const Color cyan = Color(0xFF0F8E9E);
  static const Color cyanSoft = Color(0xFFE6F7F8);
  static const Color gold = Color(0xFFF2B53C);
}

class FleetText {
  FleetText._();

  static TextStyle get hero => GoogleFonts.outfit(
    fontSize: 48,
    height: 1.02,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.8,
    color: FleetPalette.white,
  );

  static TextStyle get heroBody => GoogleFonts.manrope(
    fontSize: 18,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: FleetPalette.white.withValues(alpha: 0.78),
  );

  static TextStyle get sectionTitle => GoogleFonts.outfit(
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: FleetPalette.ink,
  );

  static TextStyle get cardTitle => GoogleFonts.outfit(
    fontSize: 18,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: FleetPalette.ink,
  );

  static TextStyle get metric => GoogleFonts.outfit(
    fontSize: 28,
    height: 1,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    color: FleetPalette.ink,
  );

  static TextStyle get displayPlate => GoogleFonts.outfit(
    fontSize: 30,
    height: 1,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.1,
    color: FleetPalette.ink,
  );

  static TextStyle get body => GoogleFonts.manrope(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: FleetPalette.ink,
  );

  static TextStyle get bodyMuted => GoogleFonts.manrope(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: FleetPalette.muted,
  );

  static TextStyle get caption => GoogleFonts.manrope(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: FleetPalette.muted,
  );

  static TextStyle get overline => GoogleFonts.manrope(
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    color: FleetPalette.muted,
  );

  static TextStyle get button => GoogleFonts.manrope(
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
  );

  static TextStyle get nav => GoogleFonts.manrope(
    fontSize: 13,
    height: 1.15,
    fontWeight: FontWeight.w700,
  );
}

class FleetDecor {
  FleetDecor._();

  static List<BoxShadow> get panelShadow => const [
    BoxShadow(color: Color(0x140F2A63), blurRadius: 28, offset: Offset(0, 12)),
  ];

  static List<BoxShadow> get softShadow => const [
    BoxShadow(color: Color(0x120C2860), blurRadius: 22, offset: Offset(0, 8)),
  ];

  static List<BoxShadow> get primaryShadow => const [
    BoxShadow(color: Color(0x331859D0), blurRadius: 24, offset: Offset(0, 10)),
  ];

  static BoxDecoration whiteCard({
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(28)),
  }) {
    return BoxDecoration(
      color: FleetPalette.white,
      borderRadius: borderRadius,
      boxShadow: panelShadow,
    );
  }
}
