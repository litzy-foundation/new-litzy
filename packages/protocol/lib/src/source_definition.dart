/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// One mailing list definition owned by the user and stored in the profile.
///
/// R60 requires an empty first run, so this value crosses the typed bus when
/// the user adds a list from either front-end.
final class SourceDefinition {
  /// Creates a source definition with its stable identity and endpoints.
  const SourceDefinition({
    required this.id,
    required this.label,
    required this.listId,
    required this.nntpHost,
    required this.nntpPort,
    required this.newsgroup,
    required this.inboxBaseUrl,
  });

  /// Stable local identifier chosen by the user.
  final String id;

  /// Human-readable label shown in the interface.
  final String label;

  /// RFC 2369 list identifier used by the trust chain.
  final String listId;

  /// NNTP host, or an empty string when only public-inbox is available.
  final String nntpHost;

  /// NNTP port used when [nntpHost] is present.
  final int nntpPort;

  /// Newsgroup mapped to this list, or empty when unavailable.
  final String newsgroup;

  /// Public-inbox base URL, or empty when only NNTP is available.
  final String inboxBaseUrl;

  /// Compares every persisted field so list changes can be asserted by value.
  @override
  bool operator ==(Object other) =>
      other is SourceDefinition &&
      other.id == id &&
      other.label == label &&
      other.listId == listId &&
      other.nntpHost == nntpHost &&
      other.nntpPort == nntpPort &&
      other.newsgroup == newsgroup &&
      other.inboxBaseUrl == inboxBaseUrl;

  /// Hashes the same fields as [operator ==].
  @override
  int get hashCode => Object.hash(
    id,
    label,
    listId,
    nntpHost,
    nntpPort,
    newsgroup,
    inboxBaseUrl,
  );
}
