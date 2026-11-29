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
