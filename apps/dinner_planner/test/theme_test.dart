// The look is kept in one file (lib/ui/theme.dart). These hold it to what it
// promises: text that can be read, in both themes; one place that names
// colors and fonts; and a picture for every section of the list.

import 'dart:io';
import 'dart:math';

import 'package:dinner_planner/core/store_order.dart';
import 'package:dinner_planner/data/produce.dart';
import 'package:dinner_planner/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// How far apart two colors are, as WCAG counts it: 1 (the same) to 21.
double contrast(Color a, Color b) {
  double light(Color c) => c.computeLuminance();
  final x = max(light(a), light(b)), y = min(light(a), light(b));
  return (x + 0.05) / (y + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    test('the ${brightness.name} theme can be read', () {
      final c = appColors(brightness);
      // Body text: 7 is the mark for small text read at arm's length.
      for (final ground in [c.surface, c.surfaceContainerLow, c.surfaceContainer, c.surfaceContainerHigh, c.surfaceContainerHighest]) {
        expect(contrast(c.onSurface, ground), greaterThan(7), reason: 'text on $ground');
        expect(contrast(c.onSurfaceVariant, ground), greaterThan(4.5), reason: 'faded text on $ground');
      }
      // Colored text and the text on colored buttons: 4.5.
      for (final (ink, ground, what) in [
        (c.primary, c.surface, 'a link'),
        (c.primary, c.surfaceContainerLow, 'a link on a card'),
        (c.onPrimary, c.primary, 'the main button'),
        (c.onPrimaryContainer, c.primaryContainer, 'the chosen tab'),
        (c.onSecondaryContainer, c.secondaryContainer, 'a quiet button'),
        (c.onTertiaryContainer, c.tertiaryContainer, 'a highlight'),
        (c.secondary, c.surface, 'green text'),
      ]) {
        expect(contrast(ink, ground), greaterThan(4.5), reason: what);
      }
      // Lines that mark something to tap: 3.
      expect(contrast(c.outline, c.surface), greaterThan(3));
    });
  }

  test('titles are in the serif, at its one weight', () {
    final t = appTheme(Brightness.light).textTheme;
    for (final style in [t.headlineMedium, t.headlineSmall, t.titleLarge]) {
      expect((style?.fontFamily, style?.fontWeight), (displayFont, FontWeight.w400));
    }
    expect(t.bodyLarge?.fontFamily, isNot(displayFont), reason: 'what is read at a glance stays plain');
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: $displayFont'));
    expect(File('assets/fonts/DMSerifDisplay-Regular.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/OFL.txt').readAsStringSync(), contains('SIL Open Font License'), reason: 'the font travels with its license');
  });

  test('no screen names a color or a font of its own', () {
    for (final f in Directory('lib/ui').listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (name == 'theme.dart') continue;
      final src = f.readAsStringSync();
      // The two people's colors are who is who, not decoration.
      final colors = RegExp(r'Color\(0x').allMatches(src).length;
      expect(colors, name == 'parts.dart' ? 2 : 0, reason: '$name: colors come from the theme');
      // A code to copy is set in fixed-width letters; nothing else picks a font.
      final fonts = RegExp(r"fontFamily: '(\w+)'").allMatches(src).map((m) => m.group(1)).toSet();
      expect(fonts.difference({'monospace'}), isEmpty, reason: '$name: fonts come from the theme');
      // The serif has no bold: asking for one gets a smeared fake.
      expect(RegExp(r'(headline\w+|titleLarge)\?\.copyWith\([^)]*fontWeight').hasMatch(src), isFalse, reason: '$name: a title is never made bold');
    }
  });

  test('every section of the list has its picture', () {
    for (final key in sections.keys) {
      final f = File(sectionAsset(key));
      expect(f.existsSync(), isTrue, reason: key);
      expect(f.lengthSync(), lessThan(20 * 1024), reason: key);
    }
    final extra = Directory('assets/sections').listSync().map((f) => f.uri.pathSegments.last.replaceAll('.webp', '')).toSet().difference(sections.keys.toSet());
    expect(extra, isEmpty, reason: 'a picture for a section there is not');
  });
}
