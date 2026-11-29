/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test_helpers.dart';
import 'fake_source_source.dart';

void main() {
  initializeAppTests();

  testWidgets('a new profile shows no lists until the user adds one', (
    tester,
  ) async {
    final bundle = testBundle();
    final source = FakeSourceSource();
    final controller = SourceListController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: SourcesScreen(controller: controller, theme: bundle.theme),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(bundle.messages.sourcesEmpty), findsOneWidget);

    await tester.enterText(find.byKey(const Key('sources.id')), 'git');
    await tester.enterText(find.byKey(const Key('sources.label')), 'Git');
    await tester.enterText(
      find.byKey(const Key('sources.listId')),
      'git@vger.kernel.org',
    );
    await tester.enterText(
      find.byKey(const Key('sources.inboxUrl')),
      'https://mirror.example.invalid/git/',
    );
    await tester.ensureVisible(find.byKey(const Key('sources.add')));
    await tester.tap(find.byKey(const Key('sources.add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sources.git')), findsOneWidget);
    expect(await source.sources(), hasLength(1));

    await tester.ensureVisible(find.byKey(const Key('sources.remove')));
    await tester.tap(find.byKey(const Key('sources.remove')));
    await tester.pumpAndSettle();

    expect(find.text(bundle.messages.sourcesEmpty), findsOneWidget);
  });

  testWidgets('a failed list mutation reports the localized error', (
    tester,
  ) async {
    final bundle = testBundle();
    final source = FakeSourceSource()..fail = true;
    final controller = SourceListController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: SourcesScreen(controller: controller, theme: bundle.theme),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('sources.add')));
    await tester.tap(find.byKey(const Key('sources.add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sources.message')), findsOneWidget);
    expect(find.text(bundle.messages.sourcesError), findsOneWidget);
  });
}
