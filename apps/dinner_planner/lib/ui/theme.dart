// How the app looks, in one place.
//
// Every screen takes its colors, type and shapes from the theme built here;
// none of them names a color or a font of its own (the two people's colors
// in parts.dart are the one exception, and they are who, not decoration).
// To change the look, change this file.
//
// The look: warm paper, terracotta and a herb green, a serif for the titles
// and Roboto for everything read at a glance. Chosen for a kitchen: dark
// brown on cream is easier on the eyes than black on white, and the same
// pairs are kept at or above the contrast a small label needs (a test holds
// them there, in both the light and the dark theme).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The serif the titles are set in (assets/fonts, under the Open Font
/// License). It has one weight: never ask it for bold.
const String displayFont = 'DM Serif Display';

/// Corners: buttons and fields, cards, and sheets and dialogs.
const double cornerSmall = 14;
const double cornerCard = 20;
const double cornerSheet = 28;

const Color _seed = Color(0xFFB4532A);

ColorScheme appColors(Brightness brightness) {
  final base = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
  return brightness == Brightness.light
      ? base.copyWith(
          primary: const Color(0xFF9E3F1C),
          onPrimary: const Color(0xFFFFFFFF),
          primaryContainer: const Color(0xFFF7DCCB),
          onPrimaryContainer: const Color(0xFF3A1304),
          secondary: const Color(0xFF55672E),
          onSecondary: const Color(0xFFFFFFFF),
          secondaryContainer: const Color(0xFFDFE7C6),
          onSecondaryContainer: const Color(0xFF1B2407),
          tertiary: const Color(0xFF7A5C0A),
          onTertiary: const Color(0xFFFFFFFF),
          tertiaryContainer: const Color(0xFFF6E3A9),
          onTertiaryContainer: const Color(0xFF261A00),
          surface: const Color(0xFFFAF5EC),
          onSurface: const Color(0xFF251B14),
          onSurfaceVariant: const Color(0xFF5A4D42),
          surfaceDim: const Color(0xFFE0D7C8),
          surfaceBright: const Color(0xFFFAF5EC),
          surfaceContainerLowest: const Color(0xFFFFFDF9),
          surfaceContainerLow: const Color(0xFFF5EFE4),
          surfaceContainer: const Color(0xFFF0E9DC),
          surfaceContainerHigh: const Color(0xFFEAE2D3),
          surfaceContainerHighest: const Color(0xFFE4DBCA),
          outline: const Color(0xFF85776A),
          outlineVariant: const Color(0xFFDBCFBE),
          inverseSurface: const Color(0xFF3A2F27),
          onInverseSurface: const Color(0xFFFBEEE0),
          inversePrimary: const Color(0xFFFFB596),
          surfaceTint: const Color(0xFF9E3F1C),
        )
      : base.copyWith(
          primary: const Color(0xFFF4A683),
          onPrimary: const Color(0xFF4D1A04),
          primaryContainer: const Color(0xFF6F2D11),
          onPrimaryContainer: const Color(0xFFFFDBCB),
          secondary: const Color(0xFFC0CC96),
          onSecondary: const Color(0xFF2A3410),
          secondaryContainer: const Color(0xFF3E4B1C),
          onSecondaryContainer: const Color(0xFFDCE8B7),
          tertiary: const Color(0xFFE4C56C),
          onTertiary: const Color(0xFF3D2E00),
          tertiaryContainer: const Color(0xFF574400),
          onTertiaryContainer: const Color(0xFFFFE08D),
          surface: const Color(0xFF17120E),
          onSurface: const Color(0xFFEFE3D5),
          onSurfaceVariant: const Color(0xFFCFC0AF),
          surfaceDim: const Color(0xFF17120E),
          surfaceBright: const Color(0xFF3E342B),
          surfaceContainerLowest: const Color(0xFF110D0A),
          surfaceContainerLow: const Color(0xFF1F1914),
          surfaceContainer: const Color(0xFF241D17),
          surfaceContainerHigh: const Color(0xFF2F261F),
          surfaceContainerHighest: const Color(0xFF3A3028),
          outline: const Color(0xFF9A8B7A),
          outlineVariant: const Color(0xFF4D4136),
          inverseSurface: const Color(0xFFEFE3D5),
          onInverseSurface: const Color(0xFF362C24),
          inversePrimary: const Color(0xFF9E3F1C),
          surfaceTint: const Color(0xFFF4A683),
        );
}

/// The titles, in the serif. Laid over Material's own sizes for the rest.
const TextTheme _titles = TextTheme(
  displaySmall: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w400, letterSpacing: 0),
  headlineLarge: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w400, letterSpacing: 0),
  headlineMedium: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w400, fontSize: 30, height: 1.15, letterSpacing: 0),
  headlineSmall: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w400, fontSize: 26, height: 1.15, letterSpacing: 0),
  titleLarge: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w400, fontSize: 22, height: 1.2, letterSpacing: 0),
  labelLarge: TextStyle(fontWeight: FontWeight.w600),
);

/// The small line over a title: "THURSDAY, NOVEMBER 19".
TextStyle? eyebrow(ThemeData theme) => theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1.2);

ThemeData appTheme(Brightness brightness) {
  final c = appColors(brightness);
  final small = RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerSmall));
  return ThemeData(
    useMaterial3: true,
    colorScheme: c,
    scaffoldBackgroundColor: c.surface,
    textTheme: _titles,
    appBarTheme: AppBarThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent, scrolledUnderElevation: 0, centerTitle: false),
    cardTheme: CardThemeData(
      elevation: 0,
      color: c.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerCard), side: BorderSide(color: c.outlineVariant)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: small)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: small, side: BorderSide(color: c.outline))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: small)),
    chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: BorderSide(color: c.outlineVariant)),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(cornerSmall)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(cornerSmall), borderSide: BorderSide(color: c.outline)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: c.surfaceContainer,
      indicatorColor: c.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? c.onPrimaryContainer : c.onSurfaceVariant)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(fontSize: 12, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500, color: states.contains(WidgetState.selected) ? c.onSurface : c.onSurfaceVariant),
      ),
    ),
    dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cornerSheet))),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(cornerSheet))),
    ),
    dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1, thickness: 1),
    listTileTheme: ListTileThemeData(iconColor: c.onSurfaceVariant),
  );
}

/// Says under which license the title font is carried, where Android's
/// "licenses" page and anyone reading the app's notices will find it.
void registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([displayFont], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
}
