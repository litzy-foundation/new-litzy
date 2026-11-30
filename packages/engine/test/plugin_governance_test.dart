/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that plugin governance grants only declared capabilities and
/// never writes messages, blobs, exports or SQLite, as required by R19, R22,
/// R48 and ADR-0011 and ADR-0033.
library;

import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'plugin_fixture_paths.dart';

final class _Profile {
  _Profile() {
    directory = Directory.systemTemp.createTempSync('litzy-plugin');
    database = LocalDatabase.open(
      '${directory.path}${Platform.pathSeparator}litzy.db',
    );
    blobs = LocalBlobStore(
      Directory('${directory.path}${Platform.pathSeparator}blobs'),
    );
  }

  late final Directory directory;
  late final LocalDatabase database;
  late final LocalBlobStore blobs;

  int get blobCount =>
      Directory('${directory.path}${Platform.pathSeparator}blobs')
          .listSync(recursive: true)
          .whereType<File>()
          .length;

  void close() {
    database.close();
    directory.deleteSync(recursive: true);
  }
}

void main() {
  late PluginSchema schema;
  late PluginCatalogue catalogue;
  late PluginGovernanceRegistry registry;

  setUpAll(() {
    schema = PluginSchema.loadFromWorkspace();
    catalogue = PluginCatalogue.loadFromWorkspace();
    registry = PluginGovernanceRegistry.fromCatalogue(
      catalogue,
      schema: schema,
    );
  });

  test('a shipped declaration grants only its declared capabilities', () {
    final declaration = catalogue.declarations.first;
    final granted = registry.capabilitiesFor(declaration.identifier);
    final foreign = catalogue.declarations.last.capabilities.single;

    expect(granted, declaration.capabilities);
    for (final capability in granted) {
      expect(registry.permits(declaration.identifier, capability), isTrue);
    }
    expect(registry.permits(declaration.identifier, foreign), isFalse);
  });

  test('a missing required field has a deterministic typed error', () {
    expect(
      () => PluginCatalogue.fromYaml(
        schema: schema,
        source: pluginFixtureText('missing_field.yaml'),
      ),
      throwsA(
        isA<PluginException>().having(
          (error) => error.code,
          'code',
          schema.text(PluginSchemaKeys.errorInvalidDeclaration),
        ),
      ),
    );
  });

  test('an unknown capability has a deterministic typed error', () {
    expect(
      () => PluginCatalogue.fromYaml(
        schema: schema,
        source: pluginFixtureText('unknown_capability.yaml'),
      ),
      throwsA(
        isA<PluginException>().having(
          (error) => error.code,
          'code',
          schema.text(PluginSchemaKeys.errorUnknownCapability),
        ),
      ),
    );
  });

  test('a forbidden write capability is rejected before registration', () {
    expect(
      () => PluginCatalogue.fromYaml(
        schema: schema,
        source: pluginFixtureText('forbidden_capability.yaml'),
      ),
      throwsA(
        isA<PluginException>().having(
          (error) => error.code,
          'code',
          schema.text(PluginSchemaKeys.errorForbiddenCapability),
        ),
      ),
    );
  });

  test('duplicate identifiers fail with the same deterministic error', () {
    PluginException duplicateError() {
      try {
        PluginGovernanceRegistry.fromCatalogue(
          PluginCatalogue.fromYaml(
            schema: schema,
            source: pluginFixtureText('duplicate_declaration.yaml'),
          ),
          schema: schema,
        );
      } on PluginException catch (error) {
        return error;
      }
      throw StateError('duplicate declarations were accepted');
    }

    final first = duplicateError();
    final second = duplicateError();

    expect(first.code, schema.text(PluginSchemaKeys.errorDuplicateDeclaration));
    expect(first.toString(), second.toString());
  });

  test('governance queries leave real message and blob stores unchanged', () {
    final profile = _Profile();
    addTearDown(profile.close);
    final declaration = catalogue.declarations.first;
    final digest = profile.blobs.put(declaration.ruleReference.codeUnits);
    profile.database.insertMessages(<MessageRecord>[
      MessageRecord(
        id: declaration.identifier,
        listId: declaration.identifier,
        subject: declaration.ruleReference,
        fromAddress: declaration.identifier,
        dateEpoch: 0,
        parentId: null,
        threadRootId: declaration.identifier,
        body: declaration.ruleReference,
        checksum: digest,
      ),
    ]);
    final messagesBefore = profile.database.count;
    final blobsBefore = profile.blobCount;

    final granted = registry.capabilitiesFor(declaration.identifier);
    final permitted = registry.permits(declaration.identifier, granted.single);

    expect(permitted, isTrue);
    expect(profile.database.count, messagesBefore);
    expect(profile.blobCount, blobsBefore);
    expect(profile.blobs.verify(digest), isTrue);
  });
}
