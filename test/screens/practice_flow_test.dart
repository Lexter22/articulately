import 'package:articulately/data/content_repository.dart';
import 'package:articulately/providers/content_provider.dart';
import 'package:articulately/screens/card_count_selector_screen.dart';
import 'package:articulately/screens/flashcard_screen.dart';
import 'package:articulately/screens/practice_summary_screen.dart';
import 'package:articulately/screens/session_complete_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes.dart';

/// The practice screens with a category that holds 6 cards.
Future<void> _openCardCountSelector(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(500, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/categories',
    routes: [
      GoRoute(
        path: '/categories',
        builder: (context, state) => TextButton(
          onPressed: () => context.push('/card-count-selector'),
          child: const Text('Open category'),
        ),
      ),
      GoRoute(
        path: '/card-count-selector',
        builder: (context, state) => const CardCountSelectorScreen(
          categoryId: 'warmups',
          difficulty: 'easy',
        ),
      ),
      GoRoute(
        path: '/flashcard',
        builder: (context, state) =>
            const FlashcardScreen(categoryId: 'warmups', difficulty: 'easy'),
      ),
      GoRoute(
        path: '/complete',
        builder: (context, state) => const SessionCompleteScreen(),
      ),
      GoRoute(
        path: '/summary',
        builder: (context, state) => const PracticeSummaryScreen(),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        contentRepositoryProvider.overrideWithValue(
          ContentRepository(
            dataSource: FakeContentDataSource(cards: fakeCards(6)),
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.tap(find.text('Open category'));
  await tester.pumpAndSettle();
}

Future<void> _startQuickSession(WidgetTester tester) async {
  await tester.tap(find.text('Quick'));
  await tester.pumpAndSettle();
}

Future<void> _swipeRight(WidgetTester tester) async {
  await tester.drag(find.byType(GestureDetector).first, const Offset(200, 0));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tapping Next through every card does not finish', (
    tester,
  ) async {
    await _openCardCountSelector(tester);
    await _startQuickSession(tester);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Set Complete!'), findsNothing);
    expect(find.text('Almost there! 5 cards to review'), findsOneWidget);
    await tester.tap(find.byTooltip('Exit session'));
    await tester.pumpAndSettle();
  });

  testWidgets('summary shows the number of cards practiced', (tester) async {
    await _openCardCountSelector(tester);
    await _startQuickSession(tester);

    for (var i = 0; i < 5; i++) {
      await _swipeRight(tester);
    }
    await tester.tap(find.text('Check summary'));
    await tester.pumpAndSettle();

    final cardsStat = find.ancestor(
      of: find.text('Cards'),
      matching: find.byType(Column),
    );
    expect(
      find.descendant(of: cardsStat.first, matching: find.text('5')),
      findsOneWidget,
    );
  });

  testWidgets('a new session starts its timer from zero', (tester) async {
    await _openCardCountSelector(tester);
    await _startQuickSession(tester);
    await tester.pump(const Duration(seconds: 30));
    await tester.tap(find.byTooltip('Exit session'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('0:00 min'), findsOneWidget);
    await tester.tap(find.byTooltip('Exit session'));
    await tester.pumpAndSettle();
  });
}
