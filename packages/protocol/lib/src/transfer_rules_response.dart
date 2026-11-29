/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Reports what one declarative transfer pass did.
final class TransferRulesResponse extends LmlpResponse {
  /// Creates a response with the imported and exported counts.
  const TransferRulesResponse(super.id, this.imported, this.exported);

  /// Number of newly persisted messages.
  final int imported;

  /// Number of messages included in verified exports.
  final int exported;
}
