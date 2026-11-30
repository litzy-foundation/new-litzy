/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that the declarative plugin governance schema fails closed when a
/// versioned resource is malformed, as required by R16, R57 and R72.
library;

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'plugin_fixture_paths.dart';

void main() {
  test('an unsupported schema version is rejected', () {
    expect(
      () => PluginSchema.fromYaml(
        pluginFixtureText('invalid_schema_version.yaml'),
      ),
      throwsStateError,
    );
  });

  test('a missing schema key is rejected when it is read', () {
    final schema = PluginSchema.fromYaml(
      pluginFixtureText('invalid_schema_missing_key.yaml'),
    );

    expect(
      () => schema.valuesOf(PluginSchemaKeys.kindValues),
      throwsStateError,
    );
  });

  test('a non-mapping schema vocabulary is rejected when it is read', () {
    final schema = PluginSchema.fromYaml(
      pluginFixtureText('invalid_schema_non_mapping.yaml'),
    );

    expect(
      () => schema.valuesOf(PluginSchemaKeys.kindValues),
      throwsStateError,
    );
  });

  test('a non-string schema list value is rejected when it is read', () {
    final schema = PluginSchema.fromYaml(
      pluginFixtureText('invalid_schema_string.yaml'),
    );

    expect(
      () => schema.strings(PluginSchemaKeys.forbiddenCapabilityValues),
      throwsStateError,
    );
  });
}
