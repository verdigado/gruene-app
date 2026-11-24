import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/app/widgets/paged_list.dart';

void main() {
  setUp(() => GetIt.I.registerSingleton<LoadingOverlay>(LoadingOverlay()));

  tearDown(() => GetIt.I.reset());

  Widget buildList({
    required Future<List<String>> Function(int offset, int limit) fetchPage,
    List<Object?> refetchKey = const [],
  }) => MaterialApp(
    home: Scaffold(
      body: PagedList<String>(
        fetchPage: fetchPage,
        refetchKey: refetchKey,
        itemBuilder: (context, item, _) => SizedBox(height: 50, child: Text(item)),
        noResultsMessage: 'no results',
        pageSize: 2,
      ),
    ),
  );

  Future<void> pullToRefresh(WidgetTester tester) async {
    await tester.fling(find.text('a'), const Offset(0, 300), 1000);
    await tester.pump();
    // Finish the scroll and the indicator settle animation, after which onRefresh is called
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('keeps the items visible while refreshing and replaces them afterwards', (tester) async {
    var calls = 0;
    final refresh = Completer<List<String>>();
    await tester.pumpWidget(buildList(fetchPage: (offset, _) => ++calls == 1 ? Future.value(['a']) : refresh.future));
    await tester.pumpAndSettle();

    await pullToRefresh(tester);

    expect(calls, 2);
    expect(find.text('a'), findsOneWidget);

    refresh.complete(['b']);
    await tester.pumpAndSettle();

    expect(find.text('a'), findsNothing);
    expect(find.text('b'), findsOneWidget);
  });

  testWidgets('keeps the items and shows a snack bar if refreshing fails', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      buildList(fetchPage: (offset, _) => ++calls == 1 ? Future.value(['a']) : Future.error(Exception('offline'))),
    );
    await tester.pumpAndSettle();

    await pullToRefresh(tester);
    await tester.pumpAndSettle();

    expect(find.text('a'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('discards the refreshed items if the list was reloaded in the mean time', (tester) async {
    final refresh = Completer<List<String>>();
    var calls = 0;
    Future<List<String>> fetchPage(int offset, int limit) => switch (++calls) {
      1 => Future.value(['a']),
      2 => refresh.future,
      _ => Future.value(['filtered']),
    };
    await tester.pumpWidget(buildList(fetchPage: fetchPage, refetchKey: ['all']));
    await tester.pumpAndSettle();

    await pullToRefresh(tester);
    await tester.pumpWidget(buildList(fetchPage: fetchPage, refetchKey: ['filter']));
    // The refresh indicator is still animating, so pumpAndSettle cannot be used
    await tester.pump();
    await tester.pump();
    expect(find.text('filtered'), findsOneWidget);

    refresh.complete(['outdated']);
    await tester.pumpAndSettle();

    expect(find.text('outdated'), findsNothing);
    expect(find.text('filtered'), findsOneWidget);
  });
}
