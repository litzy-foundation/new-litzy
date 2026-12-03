/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that plugin governance is reachable through the typed engine.
///
/// R19 and R22 require one governed surface for sources, filters and local
/// agents, and ADR-0048 serves it through the engine contract instead of engine
/// internals. The verb reads metadata only, so it needs no open profile and it
/// never writes a message, a blob, an export or SQLite.
library;

import 'package:engine/engine.dart';
import 'package:engine/src/request_handler.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

import 'plugin_fixture_paths.dart';

void main() {
  test('the typed verb reports the governed plugin surface', () async {
    final client = await EngineClient.start();
    addTearDown(client.close);

    final response = await client.sendRequest(
      const PluginGovernanceRequest('plugins'),
    );

    expect(response, isA<PluginGovernanceResponse>());
    final governance = response as PluginGovernanceResponse;
    final catalogue = PluginCatalogue.loadFromWorkspace();
    final forbidden = PluginSchema.loadFromWorkspace().strings(
      PluginSchemaKeys.forbiddenCapabilityValues,
    );

    expect(governance.declarations, isNotEmpty);
    expect(
      governance.declarations.map((declaration) => declaration.identifier),
      catalogue.declarations.map((declaration) => declaration.identifier),
    );
    expect(
      governance.permittedCapabilities.map((capability) => capability.value),
      isNotEmpty,
    );
    expect(
      governance.permittedCapabilities.map((capability) => capability.value),
      everyElement(isNot(isIn(forbidden))),
    );
  });

  test(
    'a forbidden write capability is refused through the typed verb',
    () async {
      addTearDown(PluginResources.clear);
      final schema = PluginResources.schemaSource;
      PluginResources.install(
        schema: schema,
        catalogue: pluginFixtureText('forbidden_capability.yaml'),
      );
      final forbiddenCode = PluginSchema.fromYaml(schema)
          .text(PluginSchemaKeys.errorForbiddenCapability);

      final response = await EngineRequestHandler().handle(
        const PluginGovernanceRequest('plugins'),
      );

      expect(response, isA<ErrorResponse>());
      expect((response as ErrorResponse).code, forbiddenCode);
    },
  );
}
