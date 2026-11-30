/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Failure that names the hosted acceptance phase which did not complete.
///
/// A stalled command and a nonzero command both carry the phase name and the
/// last observed output, so a hosted log can identify the failed boundary
/// without waiting for the job runner to cancel the step.
library;

import 'package:core/core.dart';

/// Reports a failed or timed out hosted acceptance phase.
final class IosAcceptancePhaseException implements Exception {
  /// Creates a failure for [phase] with its [reason] and retained [tail].
  const IosAcceptancePhaseException(this.phase, this.reason, this.tail);

  /// Named phase that did not complete.
  final String phase;

  /// Status recorded when the phase failed.
  final String reason;

  /// Last output lines observed before the failure.
  final List<String> tail;

  @override
  String toString() {
    final resources = SeparatorResources.current;
    final space = resources.text(SeparatorKeys.textSpace);
    final colon = resources.text(SeparatorKeys.textColon);
    return '$phase $reason$colon ${tail.join(space)}';
  }
}
