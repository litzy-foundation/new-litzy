/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Entry point for deterministic hosted iOS acceptance.
///
/// The workflow calls `prepare` once to establish a verified simulator state
/// and `drive` once to prepare bundled assets and launch the compiled client.
/// Both commands use the declarative settings and the named phase runner.
library;

import 'dart:io';

import 'ios_acceptance_runner.dart';
import 'ios_acceptance_settings.dart';
import 'ios_acceptance_simulator.dart';

Future<void> main(List<String> arguments) async {
  try {
    if (arguments.length != 2) {
      throw StateError('an iOS acceptance command and device are required');
    }
    final command = arguments.first;
    final deviceId = arguments.last;
    if (deviceId.isEmpty) {
      throw StateError('the simulator device identifier is empty');
    }
    final settings = await IosAcceptanceSettings.load();
    final runner = IosAcceptanceRunner(settings);
    final simulator = IosAcceptanceSimulator(settings, runner);
    switch (command) {
      case 'prepare':
        await simulator.prepare(deviceId);
      case 'drive':
        await runner.runPhase(
          settings.phasePrepareAssets,
          settings.phaseTimeout,
          <String>[settings.prepareCommand, ...settings.prepareArguments],
        );
        await simulator.assertReady(deviceId);
        await runner.runPhase(
          settings.phaseIntegrationTest,
          settings.phaseTimeout,
          <String>[
            settings.integrationCommand,
            ...settings.integrationArguments,
            settings.deviceOption,
            deviceId,
          ],
        );
      default:
        throw StateError('unknown iOS acceptance command');
    }
  } on Object catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}
