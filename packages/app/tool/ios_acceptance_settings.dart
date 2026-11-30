/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Declarative settings for the hosted iOS acceptance lifecycle.
///
/// Command arguments, state names, deadlines and report markers all come from
/// `data/ci/ios_acceptance.yaml`, as required by R57 and ADR-0045. A source run
/// finds the resource by walking up from the current directory, so the tool can
/// be launched from the Flutter package or from the workspace root.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

/// Immutable snapshot of the hosted iOS acceptance settings.
final class IosAcceptanceSettings {
  const IosAcceptanceSettings._({
    required this.command,
    required this.subcommand,
    required this.listDevicesArguments,
    required this.shutdownArguments,
    required this.bootArguments,
    required this.readinessArguments,
    required this.readinessDeviceIndex,
    required this.bootedState,
    required this.shutdownState,
    required this.udidKey,
    required this.stateKey,
    required this.devicesKey,
    required this.availabilityKey,
    required this.integrationCommand,
    required this.integrationArguments,
    required this.deviceOption,
    required this.prepareCommand,
    required this.prepareArguments,
    required this.pollInterval,
    required this.stateTimeout,
    required this.shutdownTimeout,
    required this.bootTimeout,
    required this.readinessTimeout,
    required this.phaseTimeout,
    required this.terminationGrace,
    required this.phaseDeviceState,
    required this.phaseShutdown,
    required this.phaseShutdownState,
    required this.phaseBoot,
    required this.phaseBootState,
    required this.phaseReadiness,
    required this.phasePrepareAssets,
    required this.phaseIntegrationTest,
    required this.phaseStartMarker,
    required this.phaseCompleteMarker,
    required this.phaseFailedMarker,
    required this.phaseTimeoutMarker,
    required this.lastOutputMarker,
    required this.statusStarting,
    required this.statusCompleted,
    required this.statusFailed,
    required this.statusTimedOut,
    required this.keyValueSeparator,
    required this.phaseStatusSeparator,
    required this.tailLines,
  });

  /// Reads and validates the versioned resource.
  factory IosAcceptanceSettings.fromYaml(String source) {
    final parsed = loadYaml(source);
    if (parsed is! YamlMap) {
      throw StateError('the iOS acceptance resource must be a YAML mapping');
    }
    if (parsed['version'] != 1) {
      throw StateError(
        'the iOS acceptance resource has an unsupported version',
      );
    }
    final simulator = _map(parsed, 'simulator');
    final acceptance = _map(parsed, 'acceptance');
    final readiness = _map(parsed, 'readiness');
    final phases = _map(parsed, 'phases');
    final reporting = _map(parsed, 'reporting');
    return IosAcceptanceSettings._(
      command: _text(simulator, 'command'),
      subcommand: _text(simulator, 'subcommand'),
      listDevicesArguments: _strings(simulator, 'list_devices_arguments'),
      shutdownArguments: _strings(simulator, 'shutdown_arguments'),
      bootArguments: _strings(simulator, 'boot_arguments'),
      readinessArguments: _strings(simulator, 'readiness_arguments'),
      readinessDeviceIndex: _integer(simulator, 'readiness_device_index'),
      bootedState: _text(simulator, 'booted_state'),
      shutdownState: _text(simulator, 'shutdown_state'),
      udidKey: _text(simulator, 'udid_key'),
      stateKey: _text(simulator, 'state_key'),
      devicesKey: _text(simulator, 'devices_key'),
      availabilityKey: _text(simulator, 'availability_key'),
      integrationCommand: _text(acceptance, 'command'),
      integrationArguments: _strings(acceptance, 'arguments'),
      deviceOption: _text(acceptance, 'device_option'),
      prepareCommand: _text(acceptance, 'prepare_command'),
      prepareArguments: _strings(acceptance, 'prepare_arguments'),
      pollInterval: _duration(readiness, 'poll_interval_ms'),
      stateTimeout: _duration(readiness, 'state_timeout_ms'),
      shutdownTimeout: _duration(readiness, 'shutdown_timeout_ms'),
      bootTimeout: _duration(readiness, 'boot_timeout_ms'),
      readinessTimeout: _duration(readiness, 'readiness_timeout_ms'),
      phaseTimeout: _duration(readiness, 'phase_timeout_ms'),
      terminationGrace: _duration(readiness, 'termination_grace_ms'),
      phaseDeviceState: _text(phases, 'device_state'),
      phaseShutdown: _text(phases, 'shutdown'),
      phaseShutdownState: _text(phases, 'shutdown_state'),
      phaseBoot: _text(phases, 'boot'),
      phaseBootState: _text(phases, 'boot_state'),
      phaseReadiness: _text(phases, 'readiness'),
      phasePrepareAssets: _text(phases, 'prepare_assets'),
      phaseIntegrationTest: _text(phases, 'integration_test'),
      phaseStartMarker: _text(reporting, 'phase_start'),
      phaseCompleteMarker: _text(reporting, 'phase_complete'),
      phaseFailedMarker: _text(reporting, 'phase_failed'),
      phaseTimeoutMarker: _text(reporting, 'phase_timeout'),
      lastOutputMarker: _text(reporting, 'last_output'),
      statusStarting: _text(reporting, 'status_starting'),
      statusCompleted: _text(reporting, 'status_completed'),
      statusFailed: _text(reporting, 'status_failed'),
      statusTimedOut: _text(reporting, 'status_timed_out'),
      keyValueSeparator: _text(reporting, 'key_value_separator'),
      phaseStatusSeparator: _text(reporting, 'phase_status_separator'),
      tailLines: _integer(reporting, 'tail_lines'),
    );
  }

  /// Finds and loads the resource from [start], or from the current directory.
  static Future<IosAcceptanceSettings> load([Directory? start]) async {
    var directory = start ?? Directory.current;
    while (true) {
      final resource = File.fromUri(
        directory.uri.resolve('data/ci/ios_acceptance.yaml'),
      );
      if (resource.existsSync()) {
        return IosAcceptanceSettings.fromYaml(await resource.readAsString());
      }
      final parent = directory.parent;
      if (parent.path == directory.path) {
        throw StateError('the iOS acceptance resource is missing');
      }
      directory = parent;
    }
  }

  static YamlMap _map(YamlMap parent, String key) {
    final value = parent[key];
    if (value is! YamlMap) throw StateError('$key must be a YAML mapping');
    return value;
  }

  static String _text(YamlMap parent, String key) {
    final value = parent[key];
    if (value is! String || value.isEmpty) {
      throw StateError('$key must be a non-empty string');
    }
    return value;
  }

  static List<String> _strings(YamlMap parent, String key) {
    final value = parent[key];
    if (value is! YamlList || value.nodes.isEmpty) {
      throw StateError('$key must be a non-empty YAML list');
    }
    return value.nodes
        .map((node) => node.value)
        .whereType<String>()
        .toList(growable: false);
  }

  static int _integer(YamlMap parent, String key) {
    final value = parent[key];
    if (value is! int) throw StateError('$key must be an integer');
    return value;
  }

  static Duration _duration(YamlMap parent, String key) =>
      Duration(milliseconds: _integer(parent, key));

  /// Command that owns the simulator lifecycle.
  final String command;

  /// Simulator subcommand of [command].
  final String subcommand;

  /// Arguments that list available devices as structured data.
  final List<String> listDevicesArguments;

  /// Arguments that stop a device.
  final List<String> shutdownArguments;

  /// Arguments that start a device.
  final List<String> bootArguments;

  /// Arguments that observe boot completion without spawning a host binary.
  final List<String> readinessArguments;

  /// Position of the device identifier inside [readinessArguments].
  final int readinessDeviceIndex;

  /// Structured device state that allows an application launch.
  final String bootedState;

  /// Structured device state after an explicit shutdown.
  final String shutdownState;

  /// JSON key of a device identifier.
  final String udidKey;

  /// JSON key of a device state.
  final String stateKey;

  /// JSON key of the device groups.
  final String devicesKey;

  /// JSON key that marks an available device.
  final String availabilityKey;

  /// Command that drives the compiled application.
  final String integrationCommand;

  /// Arguments of the integration command before the device option.
  final List<String> integrationArguments;

  /// Option that carries the device identifier to the integration command.
  final String deviceOption;

  /// Command that prepares bundled assets.
  final String prepareCommand;

  /// Arguments of the asset preparation command.
  final List<String> prepareArguments;

  /// Delay between two readiness observations.
  final Duration pollInterval;

  /// Deadline for one device state observation.
  final Duration stateTimeout;

  /// Deadline for an explicit shutdown and its observed state.
  final Duration shutdownTimeout;

  /// Deadline for an explicit boot and its observed state.
  final Duration bootTimeout;

  /// Deadline for the booted device to answer service queries.
  final Duration readinessTimeout;

  /// Deadline of one streamed acceptance phase.
  final Duration phaseTimeout;

  /// Grace period before a killed process group receives a final signal.
  final Duration terminationGrace;

  /// Name of the device state phase.
  final String phaseDeviceState;

  /// Name of the shutdown command phase.
  final String phaseShutdown;

  /// Name of the shutdown state phase.
  final String phaseShutdownState;

  /// Name of the boot command phase.
  final String phaseBoot;

  /// Name of the boot state phase.
  final String phaseBootState;

  /// Name of the device service readiness phase.
  final String phaseReadiness;

  /// Name of the asset preparation phase.
  final String phasePrepareAssets;

  /// Name of the integration test phase.
  final String phaseIntegrationTest;

  /// Marker written when a phase starts.
  final String phaseStartMarker;

  /// Marker written when a phase completes.
  final String phaseCompleteMarker;

  /// Marker written when a phase fails with a nonzero exit code.
  final String phaseFailedMarker;

  /// Marker written when a phase reaches its deadline.
  final String phaseTimeoutMarker;

  /// Marker that carries the last output lines of a failed phase.
  final String lastOutputMarker;

  /// Status written at phase start.
  final String statusStarting;

  /// Status written after a successful phase.
  final String statusCompleted;

  /// Status written after a nonzero phase.
  final String statusFailed;

  /// Status written after a deadline.
  final String statusTimedOut;

  /// Separator between a marker key and its value.
  final String keyValueSeparator;

  /// Separator between a phase name and its status.
  final String phaseStatusSeparator;

  /// Number of output lines retained for a failure report.
  final int tailLines;

  /// Returns a snapshot with shorter deadlines for local tests.
  IosAcceptanceSettings copyWith({
    Duration? phaseTimeout,
    Duration? terminationGrace,
  }) {
    return IosAcceptanceSettings._(
      command: command,
      subcommand: subcommand,
      listDevicesArguments: listDevicesArguments,
      shutdownArguments: shutdownArguments,
      bootArguments: bootArguments,
      readinessArguments: readinessArguments,
      readinessDeviceIndex: readinessDeviceIndex,
      bootedState: bootedState,
      shutdownState: shutdownState,
      udidKey: udidKey,
      stateKey: stateKey,
      devicesKey: devicesKey,
      availabilityKey: availabilityKey,
      integrationCommand: integrationCommand,
      integrationArguments: integrationArguments,
      deviceOption: deviceOption,
      prepareCommand: prepareCommand,
      prepareArguments: prepareArguments,
      pollInterval: pollInterval,
      stateTimeout: stateTimeout,
      shutdownTimeout: shutdownTimeout,
      bootTimeout: bootTimeout,
      readinessTimeout: readinessTimeout,
      phaseTimeout: phaseTimeout ?? this.phaseTimeout,
      terminationGrace: terminationGrace ?? this.terminationGrace,
      phaseDeviceState: phaseDeviceState,
      phaseShutdown: phaseShutdown,
      phaseShutdownState: phaseShutdownState,
      phaseBoot: phaseBoot,
      phaseBootState: phaseBootState,
      phaseReadiness: phaseReadiness,
      phasePrepareAssets: phasePrepareAssets,
      phaseIntegrationTest: phaseIntegrationTest,
      phaseStartMarker: phaseStartMarker,
      phaseCompleteMarker: phaseCompleteMarker,
      phaseFailedMarker: phaseFailedMarker,
      phaseTimeoutMarker: phaseTimeoutMarker,
      lastOutputMarker: lastOutputMarker,
      statusStarting: statusStarting,
      statusCompleted: statusCompleted,
      statusFailed: statusFailed,
      statusTimedOut: statusTimedOut,
      keyValueSeparator: keyValueSeparator,
      phaseStatusSeparator: phaseStatusSeparator,
      tailLines: tailLines,
    );
  }
}
