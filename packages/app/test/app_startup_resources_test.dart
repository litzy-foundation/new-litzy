/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:app/app.dart';
import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('startup reads and installs every declarative asset', () async {
    final startup = await AppStartupResources.load();

    expect(startup.separatorSource, isNotEmpty);
    expect(startup.sqlResources.containsEveryDeclaredKey, isTrue);
    expect(
      SeparatorResources.current.text(SeparatorKeys.textSpace).isNotEmpty,
      isTrue,
    );
    expect(SqlResources.statement(SqlKeys.setJournalMode).isEmpty, isFalse);
    expect(SchemaFile.statements(), isNotEmpty);
  });

  test('startup installs the plugin resources of a packaged client', () async {
    final startup = await AppStartupResources.load();
    addTearDown(PluginResources.clear);
    final previous = Directory.current;
    final temporary = Directory.systemTemp.createTempSync('litzy_plugins_');
    addTearDown(() {
      Directory.current = previous;
      temporary.deleteSync(recursive: true);
    });
    Directory.current = temporary;

    final registry = const PluginGovernanceService().registry();

    expect(startup.pluginSchemaSource, isNotEmpty);
    expect(startup.pluginCatalogueSource, isNotEmpty);
    expect(
      registry.declarations.map((declaration) => declaration.identifier),
      contains('local-feed-source'),
    );
    expect(
      registry.permittedCapabilities.map((capability) => capability.value),
      contains('read-local-source'),
    );
  });

  test(
    'startup installs separator resources before deriving asset keys',
    () async {
      final previous = Directory.current;
      final temporary = Directory.systemTemp.createTempSync('litzy_startup_');
      Directory.current = temporary;
      addTearDown(() {
        Directory.current = previous;
        SeparatorResources.clear();
        temporary.deleteSync(recursive: true);
      });
      SeparatorResources.clear();

      final startup = await AppStartupResources.load();

      expect(startup.sqlResources.containsEveryDeclaredKey, isTrue);
      expect(
        SeparatorResources.current.text(SeparatorKeys.textSpace).isNotEmpty,
        isTrue,
      );
    },
  );
}
