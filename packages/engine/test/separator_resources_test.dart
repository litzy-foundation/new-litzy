/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Checks the typed loader that keeps structural values outside Dart source.
///
/// R57 and ADR-0028 require code to read separators and markers by key, so the
/// loader itself is exercised here for every supported value shape.
library;

import 'package:core/core.dart';
import 'package:test/test.dart';

const List<String> _probeTextKey = <String>['probe', 'text'];
const List<String> _probeIntegerKey = <String>['probe', 'integer'];

const String _customResource = '''
version: 1
probe:
  text: alpha
  integer: 7
''';

const String _unsupportedVersion = '''
version: 2
''';

void main() {
  test('text and integer values are read by key', () {
    final resources = SeparatorResources.current;

    expect(resources.text(SeparatorKeys.textSpace), isNotEmpty);
    expect(
      resources.text(SeparatorKeys.threadTraversalKeySeparator),
      isNotEmpty,
    );
    expect(
      resources.text(SeparatorKeys.threadTraversalKeyTemplate),
      isNotEmpty,
    );
    expect(
      resources.integer(SeparatorKeys.controlLineFeedCodeUnit),
      TextTokens.lineFeed.codeUnitAt(0),
    );
  });

  test('lists of strings and bytes are read by key', () {
    final resources = SeparatorResources.current;

    expect(
      resources.strings(SeparatorKeys.resourceParents),
      isA<List<String>>(),
    );
    expect(resources.bytes(SeparatorKeys.imapLiteralSuffixBytes), isNotEmpty);
  });

  test('patterns and templates use declarative values', () {
    final resources = SeparatorResources.current;

    expect(
      resources
          .pattern(SeparatorKeys.regexWhitespace)
          .hasMatch(TextTokens.space),
      isTrue,
    );
    final rendered = resources.template(SeparatorKeys.mailReplyTemplate, {
      'subject': 'patch',
    });
    expect(rendered, startsWith(resources.text(SeparatorKeys.mailReplyPrefix)));
    expect(rendered, endsWith('patch'));
  });

  test('an installed resource replaces workspace lookup until cleared', () {
    final custom = SeparatorResources.fromYaml(_customResource);
    SeparatorResources.install(custom);
    addTearDown(SeparatorResources.clear);

    expect(SeparatorResources.current.text(_probeTextKey), 'alpha');
    expect(SeparatorResources.current.integer(_probeIntegerKey), 7);

    SeparatorResources.clear();
    expect(
      () => SeparatorResources.current.text(_probeTextKey),
      throwsStateError,
    );
  });

  test('an unsupported resource version is rejected', () {
    expect(
      () => SeparatorResources.fromYaml(_unsupportedVersion),
      throwsStateError,
    );
  });
}
