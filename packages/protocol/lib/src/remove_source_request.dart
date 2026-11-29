/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine to remove one user-owned mailing list definition.
final class RemoveSourceRequest extends LmlpRequest {
  /// Creates a remove request with the given identifier and [sourceId].
  const RemoveSourceRequest(super.id, this.sourceId);

  /// Stable identifier of the list to remove.
  final String sourceId;
}
