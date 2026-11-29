/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine for every mailing list stored in the open profile.
final class ListSourcesRequest extends LmlpRequest {
  /// Creates a source list request with the given identifier.
  const ListSourcesRequest(super.id);
}
