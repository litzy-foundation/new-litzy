/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Engine-backed implementation of the GUI transfer port.
///
/// Each pass is one typed LMLP request over the in-process bus, as required by
/// R32 and R48. The GUI never reads watched folders or writes exports itself.
library;

import 'package:protocol/protocol.dart';

import 'app_request_keys.dart';
import 'transfer_source.dart';
import 'transfer_source_exception.dart';

/// Sends declarative transfer verbs to the embedded engine.
final class EngineTransferSource implements TransferSource {
  /// Creates a source over [engine] for the profile rooted at [rootPath].
  const EngineTransferSource(this.engine, this.rootPath);

  /// Engine that answers the typed requests.
  final LmlpEngine engine;

  /// Folder that owns the watched and destination folders.
  final String rootPath;

  @override
  Future<TransferRulesResponse> run(TransferTrigger trigger) async {
    final response = await engine.send(
      RunTransferRulesRequest(
        AppRequestKeys.runTransferRules,
        rootPath,
        trigger,
      ),
    );
    return switch (response) {
      TransferRulesResponse(:final imported, :final exported) =>
        TransferRulesResponse(response.id, imported, exported),
      ErrorResponse(:final code, :final message) =>
        throw TransferSourceException(code, message),
      _ => throw const TransferSourceException(
        AppRequestKeys.unexpectedResponse,
        'the engine returned an unexpected transfer response',
      ),
    };
  }
}
