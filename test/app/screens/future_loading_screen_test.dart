import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/screens/error_screen.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/app/widgets/pull_to_refresh.dart';

void main() {
  setUp(() => GetIt.I.registerSingleton<LoadingOverlay>(LoadingOverlay()));

  tearDown(() => GetIt.I.reset());

  Widget buildScreen({required Future<String> Function() load, String? initialData}) => MaterialApp(
    home: Scaffold(
      body: FutureLoadingScreen<String>(
        load: load,
        initialData: initialData,
        buildChild: (data, extra) => PullToRefresh(
          onRefresh: extra.refresh,
          child: ListView(children: [Text(data)]),
        ),
      ),
    ),
  );

  Future<void> pullToRefresh(WidgetTester tester, Finder finder) async {
    await tester.fling(finder, const Offset(0, 300), 1000);
    await tester.pump();
    // Finish the scroll and the indicator settle animation, after which onRefresh is called
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('keeps the data visible while refreshing and shows the new data afterwards', (tester) async {
    var calls = 0;
    final refresh = Completer<String>();
    await tester.pumpWidget(buildScreen(load: () => ++calls == 1 ? Future.value('initial') : refresh.future));
    await tester.pumpAndSettle();

    await pullToRefresh(tester, find.text('initial'));

    expect(calls, 2);
    expect(find.text('initial'), findsOneWidget);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);

    refresh.complete('refreshed');
    await tester.pumpAndSettle();

    expect(find.text('refreshed'), findsOneWidget);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('keeps the data and shows a snack bar if refreshing fails', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      buildScreen(load: () => ++calls == 1 ? Future.value('initial') : Future.error(Exception('offline'))),
    );
    await tester.pumpAndSettle();

    await pullToRefresh(tester, find.text('initial'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('initial'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('allows pulling to refresh in the error state', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      buildScreen(load: () => ++calls == 1 ? Future.error(Exception('offline')) : Future.value('loaded')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ErrorScreen), findsOneWidget);

    await pullToRefresh(tester, find.byType(ErrorScreen));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('loaded'), findsOneWidget);
  });

  testWidgets('shows the initial data without loading and loads when refreshing', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      buildScreen(
        load: () async {
          calls++;
          return 'loaded';
        },
        initialData: 'initial',
      ),
    );
    await tester.pump();

    expect(calls, 0);
    expect(find.text('initial'), findsOneWidget);

    await pullToRefresh(tester, find.text('initial'));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(find.text('loaded'), findsOneWidget);
  });
}
