/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

void main() {
  test('a search hit compares by identifier, rank and snippet', () {
    const first = SearchHit(id: 'm1', rank: -1.5, snippet: 'marked body');
    const same = SearchHit(id: 'm1', rank: -1.5, snippet: 'marked body');
    const different = SearchHit(id: 'm1', rank: -1.25, snippet: 'marked body');

    expect(first, equals(same));
    expect(first.hashCode, same.hashCode);
    expect(first, isNot(equals(different)));
  });
}
