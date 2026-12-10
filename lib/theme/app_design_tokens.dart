import 'package:flutter/material.dart';

/// Unified Modern Expressive Flat Design tokens for TitipJalur (Google Stitch).
///
/// Anchored to Golden Ratio typography (`12 → 14 → 16 → 19 → 24 → 31 → 50`)
/// with Outfit display headings, Manrope UI copy, JetBrainsMono metrics,
/// Fibonacci spacing (`5, 8, 13, 21, 34, 55`), and Mineral Alabaster + Deep
/// Emerald / Ocean Teal flat tonal layering.
class AppDesignTokens {
  AppDesignTokens._();

  // ---------------------------------------------------------------------------
  // Golden Ratio Constants & Typographic Scale
  // ---------------------------------------------------------------------------

  static const double phi = 1.61803398875;
  static const double sqrtPhi = 1.27201964951;
  static const double quarterPhi = 1.12783848543;

  static const double fontBodyBase = 14.0;

  /// Strict Golden Ratio Typographic Scale (`phi = 1.618`, `sqrt(phi) = 1.272`, `phi^(1/4) = 1.128`)
  /// Anchored at `fontBodyBase = 14.0`:
  /// `11.0 (Xs) -> 12.0 (Sm) -> 14.0 (Body) -> 16.0 (Subhead) -> 19.0 (Title) -> 24.0 (Headline) -> 31.0 (Display) -> 50.0 (DisplayDesktop)`
  static const double fontSizeXs = 11.0;
  static const double fontSizeCaption = fontSizeXs;
  static const double fontSizeSm = 12.0;
  static const double fontSizeMeta = fontSizeSm;
  static const double fontSizeBody = fontBodyBase;
  static const double fontSizeSubhead = 16.0;
  static const double fontSizeTitle = 19.0;
  static const double fontSizeHeadline = 24.0;
  static const double fontSizeDisplay = 31.0;
  static const double fontSizeDisplayDesktop = 50.0;

  static const double lineHeightTight = 1.25;
  static const double lineHeightHeadline = 1.29;
  static const double lineHeightTitle = 1.37;
  static const double lineHeightSubhead = 1.38;
  static const double lineHeightMeta = 1.50;
  static const double lineHeightBody = 1.57;
  static const double lineHeightGolden = phi;

  static const String displayFontFamily = 'Outfit';
  static const String fontFamily = 'Manrope';
  static const String monoFontFamily = 'JetBrainsMono';

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // ---------------------------------------------------------------------------
  // Stitch Mineral Alabaster, Deep Emerald & Ocean Teal Palette
  // ---------------------------------------------------------------------------

  static const Color primaryEmerald = Color(0xFF004532);
  static const Color emeraldDark = Color(0xFF065F46);
  static const Color emeraldDeep = Color(0xFF003828);
  static const Color emeraldBright = Color(0xFF006A61);
  static const Color emeraldSoftBg = Color(0xFFE6F7F0);
  static const Color emeraldMutedBorder = Color(0xFFD1FAE5);
  static const Color onPrimaryContainer = Color(0xFFD1FAE5);

  static const Color secondaryTeal = Color(0xFF006A61);
  static const Color secondaryContainer = Color(0xFF0D9488);
  static const Color secondarySoft = Color(0xFFE6FAF7);
  static const Color onSecondarySoft = Color(0xFF003732);

  static const Color tertiaryAmber = Color(0xFF9B4500);
  static const Color tertiarySoft = Color(0xFFFFF3EB);
  static const Color onTertiarySoft = Color(0xFF532200);

  static const Color inkStrong = Color(0xFF181C1A);
  static const Color inkPrimary = Color(0xFF181C1A);
  static const Color inkSecondary = Color(0xFF3F4944);
  static const Color inkTertiary = Color(0xFF3F4944);
  static const Color inkMuted = Color(0xFF6F7973);
  static const Color inkSubtle = Color(0xFF6F7973);

  static const Color scaffoldBg = Color(0xFFF7FAF6);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F4F0);
  static const Color surfaceMuted = Color(0xFFECEFEB);
  static const Color surfaceHigh = Color(0xFFE6E9E5);
  static const Color hairlineBorder = Color(0xFFDCE3DE);
  static const Color hairlineSubtle = Color(0xFFECEFEB);

  static const Color successText = Color(0xFF15803D);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF14532D);

  static const Color warningText = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color dangerText = Color(0xFFBA1A1A);
  static const Color dangerBg = Color(0xFFFFDAD6);
  static const Color onDangerContainer = Color(0xFF93000A);

  static const LinearGradient brandHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryEmerald, secondaryTeal],
  );

  // ---------------------------------------------------------------------------
  // Fibonacci / Golden Ratio Spacing (3, 5, 8, 13, 21, 34, 55, 89)
  // ---------------------------------------------------------------------------

  static const double space2xs = 3.0;
  static const double spaceXs = 5.0;
  static const double elementSpacingSm = 8.0;
  static const double spaceSm = elementSpacingSm;
  static const double elementSpacingMd = 13.0;
  static const double spaceMd = elementSpacingMd;

  /// Standard horizontal page gutter (`21dp` Fibonacci step).
  static const double pageMargin = 21.0;

  /// Standard card padding (`21dp`) and compact inner padding (`13dp`).
  static const double cardPadding = 21.0;
  static const double cardCompactPadding = 13.0;
  static const double spaceLg = 21.0;

  /// Vertical section separation (`21dp` / `34dp` / `55dp` / `89dp`).
  static const double sectionSpacing = 21.0;
  static const double spaceXl = 34.0;
  static const double sectionSpacingLg = 34.0;
  static const double space2xl = 34.0;
  static const double space3xl = 55.0;
  static const double spaceDockClearance = 89.0;

  // ---------------------------------------------------------------------------
  // Golden Ratio Element & Icon Sizes (`13 -> 16 -> 21 -> 34 -> 55 -> 89`)
  // ---------------------------------------------------------------------------

  static const double iconXs = 13.0;
  static const double iconSm = 16.0;
  static const double iconMd = 21.0;
  static const double iconLg = 34.0;
  static const double iconXl = 55.0;

  static const double controlHeightSm = 34.0;
  static const double controlHeightMd = 48.0;
  static const double controlHeightLg = 55.0;
  static const double iconButtonSize = 40.0;
  static const double chartBarAreaHeight = 89.0;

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
  // Concentric Radii (8 / 13 / 21 / 26 / 34 / 9999)
  // ---------------------------------------------------------------------------

  static const double radiusSm = 8.0;
  static const double radiusDefault = 13.0;
  static const double radiusMd = 21.0;
  static const double radiusLg = 26.0;
  static const double radiusCard = radiusMd;
  static const double radiusXl = 34.0;
  static const double radiusPill = 9999.0;

  static const BorderRadius borderRadiusSm = BorderRadius.all(
    Radius.circular(radiusSm),
  );
  static const BorderRadius borderRadiusDefault = BorderRadius.all(
    Radius.circular(radiusDefault),
  );
  static const BorderRadius borderRadiusMd = BorderRadius.all(
    Radius.circular(radiusMd),
  );
  static const BorderRadius borderRadiusLg = BorderRadius.all(
    Radius.circular(radiusLg),
  );
  static const BorderRadius borderRadiusCard = borderRadiusMd;
  static const BorderRadius borderRadiusXl = BorderRadius.all(
    Radius.circular(radiusXl),
  );
  static const BorderRadius borderRadiusPill = BorderRadius.all(
    Radius.circular(radiusPill),
  );

  // ---------------------------------------------------------------------------
  // Pure Flat Color Blocking & Tonal Layering (no heavy shadows)
  // ---------------------------------------------------------------------------

  static const List<BoxShadow> shadowNone = [];
  static const List<BoxShadow> shadowAmbientSm = [];
  static const List<BoxShadow> shadowCard = [];
  static const List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Color(0x0D181C1A),
      blurRadius: 12,
      offset: Offset(0, -2),
    ),
  ];
  static const List<BoxShadow> shadowEmeraldGlow = [];

  static Border flatHairline([Color color = hairlineBorder]) =>
      Border.all(color: color, width: 1.0);

  // ---------------------------------------------------------------------------
  // Motion Timings & Curves
  // ---------------------------------------------------------------------------

  static const Duration motionStateChange = Duration(milliseconds: 150);
  static const Duration motionElasticBounce = Duration(milliseconds: 320);
  static const Duration motionSurfaceEnter = Duration(milliseconds: 280);
  static const Duration motionSurfaceExit = Duration(milliseconds: 180);

  static const Curve curveStateChange = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve curveElasticBounce = Cubic(0.34, 1.56, 0.64, 1.0);
  static const Curve curveSurfaceEnter = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve curveSurfaceExit = Cubic(0.4, 0.0, 1.0, 1.0);

  // ---------------------------------------------------------------------------
  // TextStyle Presets & Helpers (Outfit Display, Manrope Body, JetBrainsMono)
  // ---------------------------------------------------------------------------

  static const TextStyle xsStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeXs,
    fontWeight: FontWeight.w500,
    height: lineHeightMeta,
    letterSpacing: 0.1,
    color: inkMuted,
  );

  static const TextStyle captionStyle = xsStyle;

  static const TextStyle smStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeSm,
    fontWeight: FontWeight.w700,
    height: lineHeightMeta,
    letterSpacing: 0.15,
    color: inkSecondary,
  );

  static const TextStyle metaStyle = smStyle;

  static const TextStyle bodyStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: fontSizeBody,
    fontWeight: FontWeight.w500,
    height: lineHeightBody,
    color: inkPrimary,
  );

  static const TextStyle subheadStyle = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: fontSizeSubhead,
    fontWeight: FontWeight.w700,
    height: lineHeightSubhead,
    color: inkPrimary,
  );

  static const TextStyle titleStyle = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: fontSizeTitle,
    fontWeight: FontWeight.w700,
    height: lineHeightTitle,
    letterSpacing: -0.2,
    color: inkPrimary,
  );

  static const TextStyle headlineStyle = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: fontSizeHeadline,
    fontWeight: FontWeight.w700,
    height: lineHeightHeadline,
    letterSpacing: -0.3,
    color: inkStrong,
  );

  static const TextStyle displayStyle = TextStyle(
    fontFamily: displayFontFamily,
    fontSize: fontSizeDisplay,
    fontWeight: FontWeight.w800,
    height: lineHeightTight,
    letterSpacing: -0.5,
    color: inkStrong,
    fontFeatures: tabularFigures,
  );

  static const TextStyle monoStyle = TextStyle(
    fontFamily: monoFontFamily,
    fontSize: fontSizeBody,
    fontWeight: FontWeight.w600,
    height: 1.43,
    color: inkPrimary,
    fontFeatures: tabularFigures,
  );

  static TextStyle mono({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? height,
  }) {
    return monoStyle.copyWith(
      color: color,
      fontSize: fontSize ?? fontSizeBody,
      fontWeight: fontWeight,
      height: height,
    );
  }

  static TextStyle xs({
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    bool tabular = false,
  }) {
    return xsStyle.copyWith(
      fontFamily: tabular ? monoFontFamily : fontFamily,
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
      fontFamily: tabular ? monoFontFamily : fontFamily,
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
      fontFamily: tabular ? monoFontFamily : fontFamily,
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
      fontFamily: tabular ? monoFontFamily : displayFontFamily,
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
      fontFamily: tabular ? monoFontFamily : displayFontFamily,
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
      fontFamily: tabular ? monoFontFamily : displayFontFamily,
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
      fontFamily: tabular ? monoFontFamily : displayFontFamily,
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
        headlineMedium: title(),
        headlineSmall: subhead(),
        titleLarge: title(),
        titleMedium: subhead(),
        titleSmall: body(fontWeight: FontWeight.w700, color: inkPrimary),
        bodyLarge: subhead(fontWeight: FontWeight.w500),
        bodyMedium: body(),
        bodySmall: xs(color: inkSecondary),
        labelLarge: body(fontWeight: FontWeight.w700),
        labelMedium: sm(),
        labelSmall: xs(fontWeight: FontWeight.w700),
      );
}
