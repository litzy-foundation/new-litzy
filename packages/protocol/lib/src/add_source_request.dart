/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine to store one user-owned mailing list definition.
final class AddSourceRequest extends LmlpRequest {
  /// Creates an add request with the given identifier and [definition].
  const AddSourceRequest(super.id, this.definition);

  /// Definition supplied by the user through a front-end.
  final SourceDefinition definition;
}
