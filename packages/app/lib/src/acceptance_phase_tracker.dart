/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Bounds a compiled-client startup phase and reports its outcome.
///
/// The tracker turns a silent await into a named failure before an external job
/// timeout can expire, which is the failure mode recorded in P43 and ADR-0045.
library;

import 'acceptance_reporter.dart';
import 'app_acceptance_phases.dart';

/// Runs one acceptance phase under a deterministic deadline.
final class AcceptancePhaseTracker {
  const AcceptancePhaseTracker(this._reporter, this._timeout);

  final AcceptanceReporter _reporter;
  final Duration _timeout;

  /// Reports [phase] around [operation] and bounds it by the tracker deadline.
  Future<T> run<T>(String phase, Future<T> Function() operation) async {
    _reporter.reportPhase(phase, AppAcceptancePhases.starting);
    try {
      final result = await operation().timeout(_timeout);
      _reporter.reportPhase(phase, AppAcceptancePhases.completed);
      return result;
    } on Object catch (error) {
      _reporter.reportPhase(phase, AppAcceptancePhases.failed, error);
      rethrow;
    }
  }
}
