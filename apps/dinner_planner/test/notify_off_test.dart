// Android can be holding back every notification this app posts, and nothing
// fails when it does: reminders are set and never seen. The app has to notice
// and say so.

import 'package:dinner_planner/notify/notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_ntfy.dart';
import 'habit_test.dart' show bell, phone, startApp;

void main() {
  test('a phone that may notify says nothing about it', () async {
    final model = await phone(FakeNtfy());
    expect(model.notificationsOff, isFalse);
  });

  test('a phone that may not is noticed at the start and when the app comes back', () async {
    final model = await phone(FakeNtfy());
    bell(model).allowedNow = false;
    await model.wake();
    expect(model.notificationsOff, isTrue);

    // Switched on in Android's settings while the app was behind them.
    bell(model).allowedNow = true;
    await model.wake();
    expect(model.notificationsOff, isFalse);
    model.sleep();
  });

  test('asking turns them on when Android still asks', () async {
    final model = await phone(FakeNtfy());
    bell(model).allowedNow = false;
    await model.wake();
    expect(await model.allowNotifications(orSettings: true), isTrue);
    expect(model.notificationsOff, isFalse);
    expect(bell(model).settingsOpened, 0);
    model.sleep();
  });

  test("when Android has stopped asking, its settings page is opened instead", () async {
    final model = await phone(FakeNtfy());
    bell(model)
      ..allowedNow = false
      ..grants = false;
    await model.wake();
    expect(await model.allowNotifications(orSettings: true), isFalse);
    expect(bell(model).settingsOpened, 1);
    expect(model.notificationsOff, isTrue);

    // Picking whose phone it is asks too, and never sends anyone to settings.
    await model.allowNotifications();
    expect(bell(model).settingsOpened, 1);
    model.sleep();
  });

  testWidgets('Tonight says reminders are off, and one tap puts it right', (tester) async {
    final model = await startApp(tester, FakeNtfy());
    await model.setMe('blue');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notify-card')), findsNothing);

    (model.session.notifier as SilentNotifier).allowedNow = false;
    await model.wake();
    await tester.pumpAndSettle();
    expect(find.text('Reminders are off'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notify-go')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notify-card')), findsNothing);
    expect(model.notificationsOff, isFalse);
  });

  testWidgets('nobody is told before the phone knows whose it is', (tester) async {
    final model = await startApp(tester, FakeNtfy());
    (model.session.notifier as SilentNotifier).allowedNow = false;
    await model.wake();
    await tester.pumpAndSettle();
    expect(model.notificationsOff, isTrue);
    expect(find.byKey(const ValueKey('notify-card')), findsNothing);
  });
}
