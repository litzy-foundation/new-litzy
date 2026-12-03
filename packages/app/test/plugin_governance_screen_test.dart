/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';

import 'app_test_helpers.dart';
import 'fake_plugin_governance_source.dart';

final PluginDeclaration _declaration = PluginDeclaration(
  identifier: 'local-feed-source',
  kind: const PluginKind('source'),
  capabilities: const <PluginCapability>[PluginCapability('read-local-source')],
  trustMode: const PluginTrustMode('local-only'),
  ruleReference: 'rulesets/transfer.yaml',
);

final class _FailingGovernanceSource implements PluginGovernanceSource {
  const _FailingGovernanceSource();

  @override
  Future<PluginGovernanceView> governance() async {
    throw const PluginGovernanceSourceException(
      'plugin_governance_failed',
      'the catalogue is missing',
    );
  }
}

void main() {
  initializeAppTests();

  testWidgets('the governance surface lists declarations and capabilities', (
    tester,
  ) async {
    final bundle = testBundle();
    final source = FakePluginGovernanceSource((
      declarations: <PluginDeclaration>[_declaration],
      permittedCapabilities: const <PluginCapability>[
        PluginCapability('read-local-source'),
      ],
    ));
    final controller = PluginGovernanceController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: PluginGovernanceScreen(
          controller: controller,
          theme: bundle.theme,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(bundle.messages.pluginsTitle), findsOneWidget);
    expect(find.text(bundle.messages.pluginsDescription), findsOneWidget);
    expect(find.byKey(const Key('plugins.local-feed-source')), findsOneWidget);
    expect(
      find.byKey(
        const Key('plugins.capability.local-feed-source.read-local-source'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('plugins.permitted.read-local-source')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('plugins.empty')), findsNothing);
    expect(find.byKey(const Key('plugins.error')), findsNothing);
    expect(source.calls, 1);
  });

  testWidgets('an empty installation shows the declared empty state', (
    tester,
  ) async {
    final bundle = testBundle();
    final source = FakePluginGovernanceSource((
      declarations: const <PluginDeclaration>[],
      permittedCapabilities: const <PluginCapability>[],
    ));
    final controller = PluginGovernanceController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: PluginGovernanceScreen(
          controller: controller,
          theme: bundle.theme,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plugins.empty')), findsOneWidget);
    expect(find.byKey(const Key('plugins.permitted-empty')), findsOneWidget);
  });

  testWidgets('a failed read shows the localized diagnostic', (tester) async {
    final bundle = testBundle();
    final controller = PluginGovernanceController(
      const _FailingGovernanceSource(),
      bundle.messages,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: PluginGovernanceScreen(
          controller: controller,
          theme: bundle.theme,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plugins.error')), findsOneWidget);
    expect(find.text(bundle.messages.pluginsError), findsOneWidget);
    expect(controller.state.value.busy, isFalse);
  });
}
