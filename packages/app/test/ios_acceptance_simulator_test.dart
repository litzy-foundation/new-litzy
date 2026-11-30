/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that hosted iOS readiness asks the booted device for its services.
///
/// A hosted run launched the simulator runtime's shell and another launched the
/// host's launchctl inside that runtime; both failed on an incompatible
/// libSystem. This test binds the probe to a host-side boot observation, as
/// required by R86 and ADR-0045.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/ios_acceptance_runner.dart';
import '../tool/ios_acceptance_settings.dart';
import '../tool/ios_acceptance_simulator.dart';

Directory _workspaceRoot() {
  var directory = Directory.current;
  while (true) {
    final resource = File.fromUri(
      directory.uri.resolve('data/ci/ios_acceptance.yaml'),
    );
    if (resource.existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('the workspace root is missing');
    }
    directory = parent;
  }
}

void main() {
  final settings = IosAcceptanceSettings.fromYaml(
    File.fromUri(_workspaceRoot().uri.resolve('data/ci/ios_acceptance.yaml'))
        .readAsStringSync(),
  );
  final simulator = IosAcceptanceSimulator(
    settings,
    IosAcceptanceRunner(settings),
  );

  test(
    'the readiness probe observes boot completion without a runtime process',
    () {
      final command = simulator.readinessCommand('TEST-DEVICE');
      final expected = settings.readinessArguments.toList(growable: true);
      expected.insert(settings.readinessDeviceIndex, 'TEST-DEVICE');

      expect(command, <String>[
        settings.command,
        settings.subcommand,
        ...expected,
      ]);
      expect(command, isNot(contains('/bin/sh')));
      expect(command, isNot(contains('-c')));
      expect(command, isNot(contains('spawn')));
      expect(command, isNot(contains('launchctl')));
    },
  );
}
