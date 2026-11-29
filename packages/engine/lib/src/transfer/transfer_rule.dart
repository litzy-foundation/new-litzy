/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// One declarative transfer rule for a watched local folder.
library;

import 'package:protocol/protocol.dart';

import 'transfer_format.dart';

/// A rule that imports from a watched folder and exports verified results.
final class TransferRule {
  /// Creates a rule from already validated declaration values.
  const TransferRule({
    required this.id,
    required this.trigger,
    required this.importFormat,
    required this.exportFormat,
    required this.watched,
    required this.destination,
  });

  /// Stable identifier used in state keys and exported file names.
  final String id;

  /// Event that runs this rule.
  final TransferTrigger trigger;

  /// Format of the files in the watched folder.
  final TransferFormat importFormat;

  /// Format written to the destination folder.
  final TransferFormat exportFormat;

  /// Folder below the profile root that is observed.
  final String watched;

  /// Folder below the profile root that receives exports.
  final String destination;
}
