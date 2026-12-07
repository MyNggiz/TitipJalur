import 'package:flutter/material.dart';

/// Unified design tokens for TitipJalur.
///
/// Anchors the typographic scale to the Golden Ratio ([phi] = 1.61803398875)
/// around a 14dp [fontSizeBody] baseline, paired with standardized spacing,
/// border radii, neutral surfaces, and soft ambient elevation shadows.
class AppDesignTokens {
  AppDesignTokens._();

  // ---------------------------------------------------------------------------
  // Golden Ratio Constants & Typographic Scale
  // ---------------------------------------------------------------------------

  /// Golden Ratio mathematical constant.
  static const double phi = 1.61803398875;

  /// Half-step golden ratio (phi^(1/2)).
  static const double sqrtPhi = 1.27201964951;

  /// Quarter-step golden ratio (phi^(1/4)).
  static const double quarterPhi = 1.12783848543;

  /// Anchor baseline font size (dp).
  static const double fontBodyBase = 14.0;

  /// Exact deterministic sizes derived from [fontBodyBase] * [phi]^(k/4):
  /// - xs / caption : 14 / phi^(1/2) = 11.006 -> 11.0
  /// - sm / meta    : 14 / phi^(1/4) = 12.413 -> 12.5
  /// - body         : 14 * phi^0     = 14.000 -> 14.0
  /// - subhead      : 14 * phi^(1/4) = 15.790 -> 16.0
  /// - title        : 14 * phi^(1/2) = 17.808 -> 18.0
  /// - headline     : 14 * phi^1     = 22.652 -> 22.5
  /// - display      : 14 * phi^(3/2) = 28.814 -> 29.0
  static const double fontSizeXs = 11.0;
  static const double fontSizeCaption = fontSizeXs;
  static const double fontSizeSm = 12.5;
  static const double fontSizeMeta = fontSizeSm;
  static const double fontSizeBody = fontBodyBase;
  static const double fontSizeSubhead = 16.0;
  static const double fontSizeTitle = 18.0;
  static const double fontSizeHeadline = 22.5;
  static const double fontSizeDisplay = 29.0;

  /// Golden-ratio-informed line heights.
  static const double lineHeightTight = 1.18;
  static const double lineHeightHeadline = 1.24; // ~ 2 / phi
  static const double lineHeightTitle = 1.32;
  static const double lineHeightSubhead = 1.38; // ~ 2 - 1 / phi
  static const double lineHeightMeta = 1.40;
  static const double lineHeightBody = 1.50;
  static const double lineHeightGolden = phi;

  static const String fontFamily = 'Roboto';

  /// Tabular numeric figures for aligned prices, distances, and counters.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // ---------------------------------------------------------------------------
  // Core Color Tokens
  // ---------------------------------------------------------------------------

  static const Color primaryEmerald = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF064E3B);
  static const Color emeraldDeep = Color(0xFF022C22);
  static const Color emeraldBright = Color(0xFF10B981);
  static const Color emeraldSoftBg = Color(0xFFECFDF5);
  static const Color emeraldMutedBorder = Color(0xFFA7F3D0);

  static const Color inkStrong = Color(0xFF09090B);
  static const Color inkPrimary = Color(0xFF111827);
  static const Color inkSecondary = Color(0xFF374151);
  static const Color inkTertiary = Color(0xFF4B5563);
  static const Color inkMuted = Color(0xFF6B7280);
  static const Color inkSubtle = Color(0xFF9CA3AF);

  static const Color scaffoldBg = Color(0xFFF6F7F9);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF8FAFC);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color hairlineBorder = Color(0xFFECEEF2);
  static const Color hairlineSubtle = Color(0xFFF1F5F9);

  static const Color successText = Color(0xFF047857);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color warningText = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color dangerText = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);

  // ---------------------------------------------------------------------------
  // Standardized Spacing
  // ---------------------------------------------------------------------------

  static const double spaceXs = 4.0;
  static const double elementSpacingSm = 8.0;
  static const double spaceSm = elementSpacingSm;
  static const double elementSpacingMd = 12.0;
  static const double spaceMd = elementSpacingMd;

  /// Standard horizontal page gutter (16dp).
  static const double pageMargin = 16.0;

  /// Standard interior padding for cards and bento containers (16dp).
  static const double cardPadding = 16.0;
  static const double spaceLg = 16.0;

  /// Standard vertical separation between sections (20dp / 24dp).
  static const double sectionSpacing = 20.0;
  static const double spaceXl = sectionSpacing;
  static const double sectionSpacingLg = 24.0;
  static const double space2xl = sectionSpacingLg;
  static const double space3xl = 32.0;

  static const EdgeInsets pageHorizontalInsets = EdgeInsets.symmetric(
    horizontal: pageMargin,
  );

  static const EdgeInsets pageInsets = EdgeInsets.all(pageMargin);

  static const EdgeInsets cardInsets = EdgeInsets.all(cardPadding);

  static const EdgeInsets cardCompactInsets = EdgeInsets.symmetric(
    horizontal: cardPadding,
    vertical: elementSpacingMd,
  );

  // ---------------------------------------------------------------------------
  // Border Radii (20 / 16 / 12 / 999)
  // ---------------------------------------------------------------------------

  static const double radiusSm = 12.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 20.0;
  static const double radiusCard = radiusLg;
  static const double radiusPill = 999.0;

  static const BorderRadius borderRadiusSm = BorderRadius.all(
    Radius.circular(radiusSm),
  );
  static const BorderRadius borderRadiusMd = BorderRadius.all(
    Radius.circular(radiusMd),
  );
  static const BorderRadius borderRadiusLg = BorderRadius.all(
    Radius.circular(radiusLg),
  );
  static const BorderRadius borderRadiusCard = borderRadiusLg;
  static const BorderRadius borderRadiusPill = BorderRadius.all(
    Radius.circular(radiusPill),
  );

  // ---------------------------------------------------------------------------
  // Soft Ambient Elevation Shadows (replaces heavy card borders)
  // ---------------------------------------------------------------------------

  static const List<BoxShadow> shadowNone = [];

  static const List<BoxShadow> shadowAmbientSm = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
      spreadRadius: -2,
    ),
    BoxShadow(
      color: Color(0x050F172A),
      blurRadius: 4,
      offset: Offset(0, 1),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowCard = [
    BoxShadow(
      color: Color(0x0D0F172A),
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x060F172A),
      blurRadius: 6,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 28,
      offset: Offset(0, 12),
      spreadRadius: -6,
    ),
    BoxShadow(
      color: Color(0x080F172A),
      blurRadius: 10,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowEmeraldGlow = [
    BoxShadow(
      color: Color(0x22059669),
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x0A059669),
      blurRadius: 6,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  // ---------------------------------------------------------------------------
  // TextStyle Presets & Helpers
  // ---------------------------------------------------------------------------

  static const TextStyle xsStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeXs,
    fontWeight: FontWeight.w500,
    height: lineHeightMeta,
    color: inkMuted,
  );

  static const TextStyle captionStyle = xsStyle;

  static const TextStyle smStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeSm,
    fontWeight: FontWeight.w500,
    height: lineHeightMeta,
    color: inkSecondary,
  );

  static const TextStyle metaStyle = smStyle;

  static const TextStyle bodyStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeBody,
    fontWeight: FontWeight.w400,
    height: lineHeightBody,
    color: inkPrimary,
  );

  static const TextStyle subheadStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeSubhead,
    fontWeight: FontWeight.w600,
    height: lineHeightSubhead,
    letterSpacing: -0.15,
    color: inkPrimary,
  );

  static const TextStyle titleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeTitle,
    fontWeight: FontWeight.w700,
    height: lineHeightTitle,
    letterSpacing: -0.25,
    color: inkPrimary,
  );

  static const TextStyle headlineStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeHeadline,
    fontWeight: FontWeight.w700,
    height: lineHeightHeadline,
    letterSpacing: -0.35,
    color: inkStrong,
  );

  static const TextStyle displayStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeDisplay,
    fontWeight: FontWeight.w800,
    height: lineHeightTight,
    letterSpacing: -0.5,
    color: inkStrong,
    fontFeatures: tabularFigures,
  );

  static TextStyle xs({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return xsStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle caption({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) =>
      xs(
        color: color,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        tabular: tabular,
      );

  static TextStyle sm({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return smStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle meta({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) =>
      sm(
        color: color,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        tabular: tabular,
      );

  static TextStyle body({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return bodyStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle subhead({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return subheadStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle title({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return titleStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle headline({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return headlineStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : null,
    );
  }

  static TextStyle display({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = true,
  }) {
    return displayStyle.copyWith(
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular ? tabularFigures : const [],
    );
  }

  // ---------------------------------------------------------------------------
  // Material 3 TextTheme
  // ---------------------------------------------------------------------------

  static TextTheme get textTheme => TextTheme(
        displayLarge: display(),
        displayMedium: display(fontWeight: FontWeight.w700),
        displaySmall: headline(tabular: true),
        headlineLarge: headline(),
        headlineMedium: headline(),
        headlineSmall: title(),
        titleLarge: title(),
        titleMedium: subhead(),
        titleSmall: body(fontWeight: FontWeight.w700, color: inkPrimary),
        bodyLarge: subhead(fontWeight: FontWeight.w400),
        bodyMedium: body(),
        bodySmall: sm(fontWeight: FontWeight.w400, color: inkMuted),
        labelLarge: body(fontWeight: FontWeight.w600),
        labelMedium: sm(fontWeight: FontWeight.w600),
        labelSmall: xs(fontWeight: FontWeight.w600),
      );
}
