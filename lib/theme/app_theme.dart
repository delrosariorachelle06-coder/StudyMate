import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StudyColors {
  StudyColors._();

  // Brand & Primary
  static const Color primary = Color(0xFF4F46E5);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE2DFFF);
  static const Color onPrimaryContainer = Color(0xFF0F0069);

  // Surfaces & Canvas
  static const Color background = Color(0xFFF8FAFC);
  static const Color onBackground = Color(0xFF0F172A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color onSurfaceVariant = Color(0xFF475569);
  static const Color surfaceContainerLow = Color(0xFFF1F5F9);
  static const Color surfaceContainer = Color(0xFFE2E8F0);

  // Outlines
  static const Color outline = Color(0xFF94A3B8);
  static const Color outlineVariant = Color(0xFFE2E8F0);

  // Semantic Status
  static const Color success = Color(0xFF006E2D);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFC5FFC8);
  static const Color onSuccessContainer = Color(0xFF002109);

  static const Color warning = Color(0xFF904D00);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFEDE3);
  static const Color onWarningContainer = Color(0xFF4D2600);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);

  static const Color info = Color(0xFF0053DB);
  static const Color onInfo = Color(0xFFFFFFFF);
  static const Color infoContainer = Color(0xFFEEF0FF);
  static const Color onInfoContainer = Color(0xFF00174B);

  // Subject Accents
  static const Color subjectTeal = Color(0xFF0F766E);
  static const Color subjectTealBg = Color(0xFFCCFBF1);
  static const Color subjectTealText = Color(0xFF134E4A);

  static const Color subjectAmber = Color(0xFFB45309);
  static const Color subjectAmberBg = Color(0xFFFEF3C7);
  static const Color subjectAmberText = Color(0xFF78350F);

  static const Color subjectRose = Color(0xFFBE123C);
  static const Color subjectRoseBg = Color(0xFFFFE4E6);
  static const Color subjectRoseText = Color(0xFF881337);

  static const Color subjectViolet = Color(0xFF6D28D9);
  static const Color subjectVioletBg = Color(0xFFEDE9FE);
  static const Color subjectVioletText = Color(0xFF4C1D95);
}

class StudySpacing {
  StudySpacing._();

  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 16;
  static const double gutterLg = 20;
  static const double gutterXl = 24;
  static const double section = 32;
}

class StudyRadius {
  StudyRadius._();

  static const double sm = 6;
  static const double regular = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 9999;
}

class StudyShadows {
  StudyShadows._();

  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0D0F172A),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 3,
      offset: Offset(0, 2),
    ),
  ];
}

class StudyTypography {
  StudyTypography._();

  static TextStyle displayMdMobile({Color? color}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 32 / 26,
        letterSpacing: -0.4,
        color: color ?? StudyColors.onSurface,
      );

  static TextStyle headlineLg({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.3,
        color: color ?? StudyColors.onSurface,
      );

  static TextStyle headlineMd({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
        letterSpacing: -0.2,
        color: color ?? StudyColors.onSurface,
      );

  static TextStyle titleMd({
    Color? color,
    TextDecoration? decoration,
  }) =>
      GoogleFonts.instrumentSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        letterSpacing: -0.1,
        color: color ?? StudyColors.onSurface,
        decoration: decoration,
        decorationColor: color,
      );

  static TextStyle titleSm({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0,
        color: color ?? StudyColors.onSurface,
      );

  static TextStyle bodyMd({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        letterSpacing: 0,
        color: color ?? StudyColors.onSurface,
      );

  static TextStyle bodySm({Color? color, bool tabular = false}) =>
      GoogleFonts.instrumentSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 18 / 13,
        letterSpacing: 0,
        color: color ?? StudyColors.onSurfaceVariant,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );

  static TextStyle labelLg({Color? color}) => GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 18 / 14,
        letterSpacing: 0,
        color: color ?? StudyColors.onSurface,
      );

  static TextStyle labelMd({Color? color, bool tabular = false}) =>
      GoogleFonts.instrumentSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.1,
        color: color ?? StudyColors.onSurface,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );

  static TextStyle labelSm({Color? color, bool tabular = false}) =>
      GoogleFonts.instrumentSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.2,
        color: color ?? StudyColors.onSurface,
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      );

  static TextStyle monoSm({Color? color}) => GoogleFonts.sourceCodePro(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.2,
        color: color ?? StudyColors.onPrimaryContainer,
      );
}

ThemeData buildStudyMateTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: StudyColors.background,
    colorScheme: const ColorScheme.light(
      primary: StudyColors.primary,
      onPrimary: StudyColors.onPrimary,
      primaryContainer: StudyColors.primaryContainer,
      onPrimaryContainer: StudyColors.onPrimaryContainer,
      surface: StudyColors.surface,
      onSurface: StudyColors.onSurface,
      surfaceContainerHighest: StudyColors.surfaceContainer,
      onSurfaceVariant: StudyColors.onSurfaceVariant,
      error: StudyColors.error,
      onError: StudyColors.onError,
      errorContainer: StudyColors.errorContainer,
      onErrorContainer: StudyColors.onErrorContainer,
      outline: StudyColors.outline,
      outlineVariant: StudyColors.outlineVariant,
    ),
  );
}
