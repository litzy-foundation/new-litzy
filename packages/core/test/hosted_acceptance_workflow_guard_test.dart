/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that hosted acceptance uses deterministic lifecycles.
///
/// R86 forbids an iOS acceptance fix that only extends a budget or repeats an
/// unchecked launch. R87 requires a cached and bounded Android dependency build.
/// R89 requires an unlocked keychain in the session that runs the compiled
/// macOS client. The guard reads the declarative settings, the workflow and the
/// standalone Android scripts so a reintroduced background boot, split shell
/// loop, swallowed failure, unbounded retry or missing keychain preparation
/// fails a local test before a hosted check is attempted.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

Directory _workspaceRoot() {
  var directory = Directory.current;
  while (true) {
    final resource = File.fromUri(
      directory.uri.resolve(SeparatorResources.workspaceResourcePath),
    );
    if (resource.existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('the workspace root is missing');
    }
    directory = parent;
  }
}

YamlMap _section(YamlMap parent, String key) {
  final value = parent[key];
  if (value is! YamlMap) throw StateError('the $key section is missing');
  return value;
}

void main() {
  final root = _workspaceRoot();
  final workflow = File.fromUri(root.uri.resolve('.github/workflows/ci.yml'))
      .readAsStringSync();
  final settings = loadYaml(
    File.fromUri(root.uri.resolve('data/ci/ios_acceptance.yaml'))
        .readAsStringSync(),
  ) as YamlMap;

  test(
    'the iOS job proves simulator readiness before one acceptance attempt',
    () {
      final job = workflow
          .split('  ios-e2e:')
          .last
          .split('  release-readiness:')
          .first;
      expect(job, contains('tool/ios_acceptance.dart prepare'));
      expect(job, contains('tool/ios_acceptance.dart drive'));
      expect(job, isNot(contains('nohup')));
      expect(job, isNot(contains('bootstatus')));
      expect(job, contains('simctl list runtimes'));
      expect(job, isNot(contains('sleep ')));
      expect(job, isNot(contains('continue-on-error')));
      expect(job, isNot(contains('timeout-minutes: 15')));
      expect(job, isNot(contains('Restart the simulator')));
      expect(job, isNot(contains('Repeat acceptance')));
    },
  );

  test('the macOS GUI job unlocks a keychain inside its own session', () {
    final job = workflow
        .split('  macos-gui-e2e:')
        .last
        .split('  windows-cli-e2e:')
        .first;
    final build = job.indexOf('melos run build:gui-macos');
    final keychain = job.indexOf('security create-keychain');
    final acceptance = job.indexOf('melos run test:binary:gui');

    expect(build, isNot(-1));
    expect(keychain, greaterThan(build));
    expect(acceptance, greaterThan(keychain));
    for (final line in <String>[
      "security create-keychain -p ''",
      "security unlock-keychain -p ''",
      'security default-keychain -s',
      'security list-keychains -d user -s',
      'security set-keychain-settings',
    ]) {
      expect(job, contains(line), reason: 'macOS acceptance needs $line');
    }
    expect(job, isNot(contains('KEYCHAIN_PASSWORD')));
    expect(job, isNot(contains('continue-on-error')));
  });

  test('the declarative settings name every readiness phase and marker', () {
    expect(settings['version'], 1);
    final simulator = _section(settings, 'simulator');
    final readiness = _section(settings, 'readiness');
    final phases = _section(settings, 'phases');
    final reporting = _section(settings, 'reporting');

    expect(simulator['booted_state'], 'Booted');
    expect(simulator['shutdown_state'], 'Shutdown');
    expect(simulator['readiness_arguments'], contains('io'));
    expect(simulator['readiness_arguments'], contains('screenshot'));
    expect(simulator['readiness_arguments'], contains('-'));
    expect(simulator['readiness_arguments'], isNot(contains('bootstatus')));
    expect(simulator['readiness_device_index'], 1);
    expect(simulator, isNot(contains('spawn_arguments')));
    expect(simulator, isNot(contains('launchctl_command')));
    expect(simulator, isNot(contains('uid_command')));
    for (final key in <String>[
      'poll_interval_ms',
      'state_timeout_ms',
      'shutdown_timeout_ms',
      'boot_timeout_ms',
      'readiness_timeout_ms',
      'phase_timeout_ms',
      'termination_grace_ms',
    ]) {
      expect(readiness[key], isA<int>(), reason: '$key must be declarative');
    }
    for (final key in <String>[
      'device_state',
      'shutdown',
      'shutdown_state',
      'boot',
      'boot_state',
      'readiness',
      'prepare_assets',
      'integration_test',
    ]) {
      expect(phases[key], isNotEmpty, reason: '$key must be a named phase');
    }
    for (final key in <String>[
      'phase_start',
      'phase_complete',
      'phase_failed',
      'phase_timeout',
      'last_output',
      'status_starting',
      'status_completed',
      'status_failed',
      'status_timed_out',
    ]) {
      expect(reporting[key], isNotEmpty, reason: '$key must be named');
    }
  });

  test(
    'the Android jobs cache Gradle dependencies and bound build retries',
    () {
      final setup = File.fromUri(
        root.uri.resolve('.github/actions/litzy-setup/action.yml'),
      ).readAsStringSync();
      final android = workflow
          .split('  android-build:')
          .last
          .split('  ios-build:')
          .first;

      expect(setup, contains('gradle-cache:'));
      expect(setup, contains("inputs['gradle-cache'] == 'true'"));
      expect(setup, contains('gradle/actions/setup-gradle@v4'));
      expect(android, contains('gradle-cache:'));
      expect(android, contains('ANDROID_BUILD_ATTEMPTS'));
      expect(android, contains('ANDROID_RETRY_WAIT_SECONDS'));
      expect(android, contains('sh .github/scripts/android_build.sh'));
      expect(android, contains('sh .github/scripts/android_acceptance.sh'));
      expect(android, isNot(contains('continue-on-error')));

      final buildScript = File.fromUri(
        root.uri.resolve('.github/scripts/android_build.sh'),
      ).readAsStringSync();
      final acceptanceScript = File.fromUri(
        root.uri.resolve('.github/scripts/android_acceptance.sh'),
      ).readAsStringSync();

      expect(buildScript, contains('while true; do'));
      expect(buildScript, contains('\ndone'));
      expect(buildScript, contains('melos run build:apk'));
      expect(acceptanceScript, contains('android_build.sh'));
      expect(acceptanceScript, contains('melos run test:binary:mobile'));
      expect(
        RegExp(r'melos run test:binary:mobile').allMatches(acceptanceScript),
        hasLength(1),
      );

      final emulatorJob = android
          .split('  android-e2e:')
          .last
          .split('  ios-build:')
          .first;
      final emulatorScript = emulatorJob.split('script:').last.trim();
      expect(emulatorScript, 'sh .github/scripts/android_acceptance.sh');
      expect(emulatorScript, isNot(contains('\n')));
    },
  );
}
