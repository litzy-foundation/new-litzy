/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Returns every user-owned list definition in stable order.
final class SourceListResponse extends LmlpResponse {
  /// Creates a response with the listed [sources].
  const SourceListResponse(super.id, this.sources);

  /// Definitions ordered by their stable identifier.
  final List<SourceDefinition> sources;
}
