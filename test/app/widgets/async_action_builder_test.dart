import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gruene_app/app/widgets/async_action_builder.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, Future<void> Function() action) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AsyncActionBuilder(
          action: action,
          builder: (context, onPressed) => TextButton(onPressed: onPressed, child: const Text('button')),
        ),
      ),
    ),
  );

  VoidCallback? onPressed(WidgetTester tester) => tester.widget<TextButton>(find.byType(TextButton)).onPressed;

  testWidgets('runs the action once if tapped twice in the same frame', (tester) async {
    final completer = Completer<void>();
    var calls = 0;
    await pumpButton(tester, () {
      calls++;
      return completer.future;
    });

    // Both taps use the callback of the same build, as they would before the next frame
    final callback = onPressed(tester)!;
    callback();
    callback();
    expect(calls, 1);

    completer.complete();
    await tester.pump();
  });

  testWidgets('disables the button while running and enables it afterwards', (tester) async {
    final completer = Completer<void>();
    var calls = 0;
    await pumpButton(tester, () {
      calls++;
      return completer.future;
    });

    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(onPressed(tester), isNull);

    await tester.tap(find.byType(TextButton), warnIfMissed: false);
    await tester.pump();
    expect(calls, 1);

    completer.complete();
    await tester.pump();
    expect(onPressed(tester), isNotNull);

    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(calls, 2);
  });

  testWidgets('rethrows errors and enables the button again if the action throws', (tester) async {
    await pumpButton(tester, () async => throw Exception('failed'));

    Object? error;
    runZonedGuarded(() => onPressed(tester)!(), (e, _) => error = e);
    await tester.pump();

    expect(error, isA<Exception>());
    expect(onPressed(tester), isNotNull);
  });

  testWidgets('does not update state if disposed while running', (tester) async {
    final completer = Completer<void>();
    await pumpButton(tester, () => completer.future);

    await tester.tap(find.byType(TextButton));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());

    completer.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
