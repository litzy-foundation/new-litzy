/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Widget coverage for branch guides and local reply collapse.
///
/// R82 requires the thread pane to show branches without changing the reading
/// state, so these tests exercise the compiled widget tree and its controller.
library;

import 'package:app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test_helpers.dart';
import 'fake_reading_source.dart';

void main() {
  initializeAppTests();

  late AppBundle bundle;

  setUp(() {
    bundle = testBundle();
  });

  Future<ReadingController> pumpThread(WidgetTester tester) async {
    final messages = fixtureMessages();
    final controller = ReadingController(
      FakeReadingSource(messageList: messages),
      bundle.messages,
    );
    await controller.selectThread(messages.first.id);
    await tester.pumpWidget(
      MaterialApp(
        theme: testTheme(),
        home: Scaffold(
          body: ThreadPane(controller: controller, bundle: bundle),
        ),
      ),
    );
    return controller;
  }

  testWidgets(
    'a reply card shows a guide with the declarative width and colour',
    (tester) async {
      await pumpThread(tester);

      expect(find.byType(MessageCard), findsNWidgets(2));
      final guide = tester.widget<SizedBox>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox &&
              widget.width == bundle.layout.branchGuideWidth &&
              widget.height == bundle.layout.cardPadding * 2 &&
              widget.child is Container &&
              (widget.child! as Container).color == bundle.theme.borderColor,
        ),
      );
      expect(guide.width, bundle.layout.branchGuideWidth);
    },
  );

  testWidgets('collapsing hides the reply subtree and can be expanded again', (
    tester,
  ) async {
    final controller = await pumpThread(tester);
    final state = controller.state;

    await tester.tap(find.byIcon(Icons.expand_less));
    await tester.pump();

    expect(find.byType(MessageCard), findsOneWidget);
    expect(controller.state, same(state));

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pump();

    expect(find.byType(MessageCard), findsNWidgets(2));
    expect(controller.state, same(state));
  });
}
