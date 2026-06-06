import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────
//  FLOTA CONTROL — Design System v2
//  Paleta teal eléctrico · Space Grotesk + Inter
// ─────────────────────────────────────────────

class AppColors {
  AppColors._();

  // Fondos
  static const Color background  = Color(0xFF070B14);
  static const Color surface     = Color(0xFF0D1421);
  static const Color surfaceAlt  = Color(0xFF152030);
  static const Color border      = Color(0xFF1C2D40);
  static const Color borderFocus = Color(0xFF2D4A66);

  // Brand — teal eléctrico (no azul genérico)
  static const Color primary      = Color(0xFF00C9A7);
  static const Color primaryLight = Color(0xFF33D4B8);
  static const Color primaryDark  = Color(0xFF009980);
  static const Color primaryBg    = Color(0xFF001F1A);

  // CTA — naranja seguridad
  static const Color cta     = Color(0xFFFF6835);
  static const Color ctaDark = Color(0xFFCC5228);
  static const Color ctaBg   = Color(0xFF1F0E07);

  // Semánticos
  static const Color success   = Color(0xFF22C55E);
  static const Color successBg = Color(0xFF052E14);
  static const Color warning   = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFF1C1200);
  static const Color danger    = Color(0xFFFF4444);
  static const Color dangerBg  = Color(0xFF1C0404);
  static const Color info      = Color(0xFF38BDF8);
  static const Color infoBg    = Color(0xFF041520);

  // Texto
  static const Color textPrimary   = Color(0xFFEDF2F7);
  static const Color textSecondary = Color(0xFF8899AA);
  static const Color textMuted     = Color(0xFF546070);
  static const Color textDisabled  = Color(0xFF2D3D4D);
}

// ── Espaciado (8-point grid) ──────────────────

class AppSpacing {
  AppSpacing._();

  static const double xs  = 4.0;
  static const double sm  = 8.0;
  static const double md  = 16.0;
  static const double lg  = 24.0;
  static const double xl  = 32.0;
  static const double xxl = 48.0;

  static const double tapMin     = 56.0;
  static const double tapPrimary = 64.0;

  static const EdgeInsets cardPadding   = EdgeInsets.all(md);
  static const EdgeInsets cardPaddingLg = EdgeInsets.all(lg);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: md, vertical: sm);
}

// ── Border Radius ─────────────────────────────

class AppRadius {
  AppRadius._();

  static const double sm   = 8.0;
  static const double md   = 12.0;
  static const double lg   = 16.0;
  static const double xl   = 20.0;
  static const double full = 999.0;

  static const BorderRadius card   = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius button = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius input  = BorderRadius.all(Radius.circular(md));
  static const BorderRadius badge  = BorderRadius.all(Radius.circular(full));
}

// ── Tipografía ────────────────────────────────
// Space Grotesk para headings/placa — técnico e industrial
// Inter para body — legibilidad en movimiento

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get display => GoogleFonts.spaceGrotesk(
    fontSize: 36, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -1.0, height: 1.1,
  );

  static TextStyle get h1 => GoogleFonts.spaceGrotesk(
    fontSize: 24, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.5, height: 1.2,
  );

  static TextStyle get h2 => GoogleFonts.spaceGrotesk(
    fontSize: 20, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, letterSpacing: -0.3, height: 1.3,
  );

  static TextStyle get h3 => GoogleFonts.spaceGrotesk(
    fontSize: 16, fontWeight: FontWeight.w600,
    color: AppColors.textPrimary, height: 1.4,
  );

  static TextStyle get plate => GoogleFonts.spaceGrotesk(
    fontSize: 28, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: 2.5, height: 1.1,
  );

  static TextStyle get body => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w400,
    color: AppColors.textPrimary, height: 1.5,
  );

  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w500,
    color: AppColors.textPrimary, height: 1.5,
  );

  static TextStyle get bodySm => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.5,
  );

  static TextStyle get label => GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500,
    color: AppColors.textMuted, letterSpacing: 0.4, height: 1.4,
  );

  static TextStyle get labelCaps => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w600,
    color: AppColors.textMuted, letterSpacing: 1.2, height: 1.4,
  );

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.2,
  );

  static TextStyle get buttonSm => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2,
  );
}

// ── Sombras ───────────────────────────────────

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x50000000), blurRadius: 20, offset: Offset(0, 4)),
  ];

  static List<BoxShadow> primary = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.30),
      blurRadius: 20, offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> cta = [
    BoxShadow(
      color: AppColors.cta.withValues(alpha: 0.30),
      blurRadius: 20, offset: const Offset(0, 6),
    ),
  ];
}

// ── Duraciones ────────────────────────────────

class AppDuration {
  AppDuration._();

  static const Duration fast   = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow   = Duration(milliseconds: 400);
}

// ── Haptics ───────────────────────────────────

class AppHaptics {
  AppHaptics._();

  static void light()   => HapticFeedback.lightImpact();
  static void medium()  => HapticFeedback.mediumImpact();
  static void heavy()   => HapticFeedback.heavyImpact();
  static void error()   => HapticFeedback.vibrate();
  static void success() => HapticFeedback.lightImpact();
}

// ── Decoraciones reutilizables ────────────────

class AppDecorations {
  AppDecorations._();

  static BoxDecoration card({Color? color, Color? borderColor}) => BoxDecoration(
    color: color ?? AppColors.surface,
    borderRadius: AppRadius.card,
    border: Border.all(color: borderColor ?? AppColors.border),
    boxShadow: AppShadows.card,
  );

  static BoxDecoration cardAccent({required Color accentColor}) => BoxDecoration(
    color: AppColors.surface,
    borderRadius: AppRadius.card,
    border: Border.all(color: accentColor, width: 1.5),
    boxShadow: [
      BoxShadow(
        color: accentColor.withValues(alpha: 0.12),
        blurRadius: 12, offset: const Offset(0, 2),
      ),
    ],
  );

  static InputDecoration inputField({
    required String label,
    String? hint,
    Widget? prefix,
    Widget? suffix,
  }) => InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    suffixIcon: suffix,
    labelStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
    hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textDisabled),
    filled: true,
    fillColor: AppColors.surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md, vertical: AppSpacing.md,
    ),
    border: OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: AppRadius.input,
      borderSide: const BorderSide(color: AppColors.danger, width: 2),
    ),
  );
}

// ── Status Badge ──────────────────────────────

class AppBadge {
  AppBadge._();

  static ({Color bg, Color text, Color border}) colors(AppStatus status) {
    return switch (status) {
      AppStatus.success => (bg: AppColors.successBg, text: AppColors.success, border: AppColors.success),
      AppStatus.warning => (bg: AppColors.warningBg, text: AppColors.warning, border: AppColors.warning),
      AppStatus.danger  => (bg: AppColors.dangerBg,  text: AppColors.danger,  border: AppColors.danger),
      AppStatus.info    => (bg: AppColors.infoBg,    text: AppColors.info,    border: AppColors.info),
      AppStatus.neutral => (bg: AppColors.surfaceAlt, text: AppColors.textMuted, border: AppColors.border),
    };
  }
}

enum AppStatus { success, warning, danger, info, neutral }

// ── MaterialApp Theme ─────────────────────────

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary:   AppColors.primary,
      secondary: AppColors.cta,
      surface:   AppColors.surface,
      error:     AppColors.danger,
      onPrimary: AppColors.background,
      onSurface: AppColors.textPrimary,
      onError:   AppColors.textPrimary,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: AppTextStyles.h3,
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        minimumSize: const Size(double.infinity, AppSpacing.tapMin),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTextStyles.button,
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(double.infinity, AppSpacing.tapMin),
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTextStyles.button,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, AppSpacing.tapMin),
        textStyle: AppTextStyles.buttonSm,
      ),
    ),

    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      labelStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
      hintStyle: AppTextStyles.bodySm.copyWith(color: AppColors.textDisabled),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md, vertical: AppSpacing.md,
      ),
      border: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.border, thickness: 1, space: 0,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceAlt,
      contentTextStyle: AppTextStyles.body,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      behavior: SnackBarBehavior.fixed,
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.border,
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.primary : AppColors.textMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.primaryDark : AppColors.border,
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceAlt,
      labelStyle: AppTextStyles.bodySm,
      side: const BorderSide(color: AppColors.border),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),

    listTileTheme: const ListTileThemeData(
      tileColor: Colors.transparent,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md, vertical: AppSpacing.sm,
      ),
      minLeadingWidth: 24,
      iconColor: AppColors.textSecondary,
    ),
  );
}
