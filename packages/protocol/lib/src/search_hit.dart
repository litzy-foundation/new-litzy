/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Immutable full-text hit carrying its relevance and a displayable body snippet.
///
/// SQLite FTS5 returns negative `bm25()` values, where a lower rank is a
/// stronger match. R25 and ADR-0005 keep ranking inside SQLite, so this value
/// crosses the typed bus with the rank and snippet a front-end needs.
final class SearchHit {
  /// Creates a hit with its identifier, numeric rank and snippet.
  const SearchHit({
    required this.id,
    required this.rank,
    required this.snippet,
  });

  /// Stable identifier of the matching message.
  final String id;

  /// FTS5 `bm25()` relevance value for the match.
  final double rank;

  /// Body fragment highlighted with declarative markers.
  final String snippet;

  /// Compares every field so ranked results can be asserted by value.
  @override
  bool operator ==(Object other) =>
      other is SearchHit &&
      other.id == id &&
      other.rank == rank &&
      other.snippet == snippet;

  /// Hashes the same fields as [operator ==].
  @override
  int get hashCode => Object.hash(id, rank, snippet);
}
