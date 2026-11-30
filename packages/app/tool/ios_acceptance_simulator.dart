/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Deterministic simulator lifecycle for hosted iOS acceptance.
///
/// A device is explicitly stopped before it is booted, and both states are
/// observed from `simctl` rather than inferred from a background command. The
/// launch gate observes boot completion through the simulator host service, as
/// recorded in ADR-0045.
library;

import 'dart:convert';

import 'ios_acceptance_phase_exception.dart';
import 'ios_acceptance_runner.dart';
import 'ios_acceptance_settings.dart';

/// Establishes and verifies the simulator state required by an acceptance run.
final class IosAcceptanceSimulator {
  const IosAcceptanceSimulator(this._settings, this._runner);

  final IosAcceptanceSettings _settings;
  final IosAcceptanceRunner _runner;

  /// Stops an already booted device, boots it and proves service readiness.
  ///
  /// `shutdown` and `boot` are synchronous commands. Their success is the state
  /// transition, and the launch gate observes boot completion through the
  /// simulator host service. Listing every simulator device after either
  /// command stalled in a hosted attempt, so no post-command listing is used.
  Future<void> prepare(String deviceId) async {
    final state = await _state(deviceId);
    if (state != _settings.shutdownState) {
      await _runner.runPhase(
        _settings.phaseShutdown,
        _settings.shutdownTimeout,
        _simctl(_settings.shutdownArguments, deviceId),
      );
    }
    await _runner.runPhase(
      _settings.phaseBoot,
      _settings.bootTimeout,
      _simctl(_settings.bootArguments, deviceId),
    );
    await _waitForReadiness(deviceId);
  }

  /// Verifies the launch gate again after a build or asset preparation.
  Future<void> assertReady(String deviceId) async {
    await _waitForReadiness(deviceId);
  }

  Future<void> _waitForReadiness(String deviceId) async {
    final watch = Stopwatch()..start();
    var tail = <String>[];
    while (true) {
      try {
        await _runner.probe(
          _settings.phaseReadiness,
          _settings.stateTimeout,
          readinessCommand(deviceId),
        );
        return;
      } on IosAcceptancePhaseException catch (error) {
        tail = error.tail;
      }
      if (watch.elapsed >= _settings.readinessTimeout) {
        _timeout(_settings.phaseReadiness, tail);
      }
      await Future<void>.delayed(_settings.pollInterval);
    }
  }

  /// Builds the readiness probe for one booted device.
  ///
  /// The command observes boot completion through the simulator host service, so
  /// no binary from the host is started inside the simulator runtime, as required
  /// by R86 and ADR-0045.
  List<String> readinessCommand(String deviceId) {
    final arguments = _settings.readinessArguments.toList(growable: true);
    final index = _settings.readinessDeviceIndex;
    if (index < 0 || index > arguments.length) {
      throw StateError('the readiness device position is outside the command');
    }
    arguments.insert(index, deviceId);
    return <String>[_settings.command, _settings.subcommand, ...arguments];
  }

  Never _timeout(String phase, List<String> detail) {
    _runner.report(
      _settings.phaseTimeoutMarker,
      phase,
      _settings.statusTimedOut,
      detail,
    );
    throw IosAcceptancePhaseException(phase, _settings.statusTimedOut, detail);
  }

  Future<String> _state(String deviceId) async {
    final output = await _runner.probe(
      _settings.phaseDeviceState,
      _settings.stateTimeout,
      _simctl(_settings.listDevicesArguments),
    );
    final decoded = jsonDecode(output);
    if (decoded is! Map<String, dynamic>) {
      throw StateError('simctl did not return a device mapping');
    }
    final devices = decoded[_settings.devicesKey];
    if (devices is! Map<String, dynamic>) {
      throw StateError('simctl did not return a device group mapping');
    }
    for (final runtime in devices.values) {
      if (runtime is! List<dynamic>) continue;
      for (final device in runtime) {
        if (device is! Map<String, dynamic>) continue;
        if (device[_settings.availabilityKey] != true) continue;
        if (device[_settings.udidKey] != deviceId) continue;
        final state = device[_settings.stateKey];
        if (state is! String) {
          throw StateError('the simulator device has no string state');
        }
        return state;
      }
    }
    throw StateError('the requested simulator device is not available');
  }

  List<String> _simctl(List<String> arguments, [String? deviceId]) {
    return <String>[
      _settings.command,
      _settings.subcommand,
      ...arguments,
      ?deviceId,
    ];
  }
}
