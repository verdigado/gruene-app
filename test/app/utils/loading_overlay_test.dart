import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/i18n/translations.g.dart';

void main() {
  late LoadingOverlay overlay;

  setUp(() {
    overlay = LoadingOverlay();
    GetIt.I.registerSingleton<LoadingOverlay>(overlay);
  });

  tearDown(() => GetIt.I.reset());

  /// Pumps an empty screen and returns a context below the root navigator.
  Future<BuildContext> pumpScreen(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (builderContext) {
              context = builderContext;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return context;
  }

  // The overlay contains an endlessly animating progress indicator, so pumpAndSettle cannot be used while it is shown
  Finder findOverlay() => find.byType(CircularProgressIndicator);

  testWidgets('shows the overlay while loading and hides it afterwards', (tester) async {
    final context = await pumpScreen(tester);
    final completer = Completer<String>();

    final result = tryAndNotify(function: () => completer.future, context: context);
    await tester.pump();

    expect(findOverlay(), findsOneWidget);
    expect(overlay.isShown, isTrue);

    completer.complete('done');
    await tester.pump();

    expect(await result, 'done');
    expect(findOverlay(), findsNothing);
    expect(overlay.isShown, isFalse);
  });

  testWidgets('shows a single overlay for overlapping calls and hides it after the last one', (tester) async {
    final context = await pumpScreen(tester);
    final first = Completer<void>();
    final second = Completer<void>();

    final firstResult = tryAndNotify(function: () => first.future, context: context);
    final secondResult = tryAndNotify(function: () => second.future, context: context);
    await tester.pump();

    expect(findOverlay(), findsOneWidget);

    first.complete();
    await firstResult;
    await tester.pump();

    expect(findOverlay(), findsOneWidget);
    expect(overlay.isShown, isTrue);

    second.complete();
    await secondResult;
    await tester.pump();

    expect(findOverlay(), findsNothing);
    expect(overlay.isShown, isFalse);
  });

  testWidgets('hides the overlay and shows a snack bar if loading fails', (tester) async {
    final context = await pumpScreen(tester);

    final result = tryAndNotify<String>(function: () async => throw Exception('boom'), context: context);
    await tester.pump();

    expect(await result, isNull);
    await tester.pumpAndSettle();

    expect(findOverlay(), findsNothing);
    expect(overlay.isShown, isFalse);
    expect(find.text(t.error.unknown), findsOneWidget);
  });

  testWidgets('uses setLoading instead of the overlay if provided', (tester) async {
    final context = await pumpScreen(tester);
    final completer = Completer<void>();
    final loadingStates = <bool>[];

    final result = tryAndNotify(function: () => completer.future, context: context, setLoading: loadingStates.add);
    await tester.pump();

    expect(findOverlay(), findsNothing);
    expect(loadingStates, [true]);

    completer.complete();
    await result;
    await tester.pump();

    expect(loadingStates, [true, false]);
    expect(overlay.isShown, isFalse);
  });
}
