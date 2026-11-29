/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Reports how many messages an export wrote to the local file.
final class ExportResponse extends LmlpResponse {
  /// Creates a response with the exported [count].
  const ExportResponse(super.id, this.count);

  /// Number of messages included in the exported thread.
  final int count;
}
