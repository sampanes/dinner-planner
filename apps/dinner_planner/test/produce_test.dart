// Pictures on the shopping list: the files, the list of them, and the row.

import 'dart:convert';
import 'dart:io';

import 'package:dinner_planner/data/pictures.dart';
import 'package:dinner_planner/data/produce.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_ntfy.dart';
import 'habit_test.dart' show startApp, today;

void main() {
  test('the list of pictures is the files in the folder, both sizes of each', () {
    final files = {for (final f in Directory('assets/produce').listSync()) f.uri.pathSegments.last};
    expect(files, {for (final id in pictured) ...['$id.webp', '$id.thumb.webp']}, reason: 'run tool/cut_produce.py --index');
    for (final id in pictured) {
      // A small picture is small: it is drawn on every row.
      expect(File(thumbAsset(id)).lengthSync(), lessThan(20 * 1024), reason: id);
      expect(File(wholeAsset(id)).lengthSync(), lessThan(120 * 1024), reason: id);
    }
  });

  test('every picture is of something the recipes use, under the name they use', () {
    final recipes = jsonDecode(File('../../data/runtime/recipes.runtime.json').readAsStringSync());
    final list = recipes is Map ? recipes['recipes'] as List : recipes as List;
    final used = {
      for (final r in list)
        for (final i in (r as Map)['ingredients'] as List) (i as Map)['id'],
    };
    expect(pictured.difference(used), isEmpty);
    expect(sameAs.keys.toSet().difference(used), isEmpty);
    expect(sameAs.values.toSet().difference(pictured), isEmpty);
  });

  test('an ingredient is drawn with its own picture, a stand-in, or none', () {
    expect(pictureOf('parsley'), 'parsley');
    expect(pictureOf('onion'), 'yellow-onion');
    expect(pictureOf('ground-beef'), isNull);
  });

  testWidgets('a row shows the picture; a tap on it opens the whole thing and ticks nothing', (tester) async {
    final model = await startApp(tester, FakeNtfy());
    await model.setMe('blue');
    await model.setMeal(today, 'beef-chili');
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();

    final picture = find.byKey(const ValueKey('pic-yellow-onion'));
    expect(picture, findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('shop-ground-beef')), matching: find.byType(Image)), findsNothing);

    await tester.tap(picture);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pic-whole')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('pic-whole')), matching: find.text('Onion')), findsOneWidget);
    expect(model.shoppingGot, isEmpty);

    // Anywhere on it closes it.
    await tester.tap(find.byKey(const ValueKey('pic-whole')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pic-whole')), findsNothing);

    // The rest of the row still ticks the line.
    await tester.tap(find.byKey(const ValueKey('shop-onion')));
    await tester.pumpAndSettle();
    expect([for (final l in model.shoppingGot) l.id], ['onion']);
  });
}
