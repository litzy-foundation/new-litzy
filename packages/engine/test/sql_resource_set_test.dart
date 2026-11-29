/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  setUp(() {
    SqlResources.clear();
    SchemaFile.clear();
  });

  tearDown(() {
    SqlResources.clear();
    SchemaFile.clear();
  });

  test('a snapshot returns the text supplied by the packaged client', () {
    final resources = SqlResourceSet.fromTexts(
      schema: 'first part; second part;',
      statements: {SqlKeys.setJournalMode: 'injected statement'},
    );

    expect(resources.schema, 'first part; second part;');
    expect(resources.statement(SqlKeys.setJournalMode), 'injected statement');
    expect(resources.containsEveryDeclaredKey, isFalse);
  });

  test('a snapshot rejects an invalid or missing key', () {
    final resources = SqlResourceSet.fromTexts(
      schema: 'schema',
      statements: const {},
    );

    expect(
      () => SqlResourceSet.fromTexts(
        schema: 'schema',
        statements: {'nested/name.sql': 'value'},
      ),
      throwsStateError,
    );
    expect(
      () => resources.statement(SqlKeys.setJournalMode),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains(SqlKeys.setJournalMode),
        ),
      ),
    );
  });

  test('installed resources replace filesystem lookup', () {
    final resources = SqlResourceSet.fromTexts(
      schema: 'one; two;',
      statements: {SqlKeys.setJournalMode: 'injected statement'},
    );
    SqlResourceInstaller.install(resources);

    expect(
      SqlResources.statement(SqlKeys.setJournalMode),
      'injected statement',
    );
    expect(SchemaFile.statements(), ['one', 'two']);

    SqlResources.clear();
    SchemaFile.clear();
    expect(
      SqlResources.statement(SqlKeys.setJournalMode),
      isNot('injected statement'),
    );
  });
}
