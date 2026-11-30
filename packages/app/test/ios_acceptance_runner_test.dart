/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that the hosted iOS phase runner fails at its own deadline.
///
/// The recorded hosted failures waited until the job cancelled a silent step.
/// These cases prove that a stalled phase is terminated and reported by name
/// without waiting for an external runner timeout.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/ios_acceptance_phase_exception.dart';
import '../tool/ios_acceptance_runner.dart';
import '../tool/ios_acceptance_settings.dart';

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

File _script(Directory directory, String name, String source) {
  final file = File.fromUri(directory.uri.resolve(name))
    ..writeAsStringSync(source);
  return file;
}

void main() {
  final settings =
      IosAcceptanceSettings.fromYaml(
        File.fromUri(
          _workspaceRoot().uri.resolve('data/ci/ios_acceptance.yaml'),
        ).readAsStringSync(),
      ).copyWith(
        phaseTimeout: const Duration(milliseconds: 400),
        terminationGrace: const Duration(milliseconds: 100),
      );
  final runner = IosAcceptanceRunner(settings);
  final completionDeadline = const Duration(seconds: 30);

  test('a completed phase returns its exit code', () async {
    final directory = Directory.systemTemp.createTempSync('litzy-ios-phase');
    addTearDown(() => directory.deleteSync(recursive: true));
    final script = _script(directory, 'complete.dart', 'void main() {}');

    final code = await runner.runPhase(
      settings.phasePrepareAssets,
      completionDeadline,
      <String>['dart', script.path],
    );

    expect(code, 0);
  });

  test(
    'a stalled phase fails at the runner deadline and names the phase',
    () async {
      final directory = Directory.systemTemp.createTempSync('litzy-ios-hang');
      addTearDown(() => directory.deleteSync(recursive: true));
      final script = _script(
        directory,
        'hang.dart',
        'void main() { while (true) {} }',
      );
      final watch = Stopwatch()..start();

      await expectLater(
        runner.runPhase(
          settings.phaseIntegrationTest,
          settings.phaseTimeout,
          <String>['dart', script.path],
        ),
        throwsA(
          isA<IosAcceptancePhaseException>()
              .having(
                (error) => error.phase,
                'phase',
                settings.phaseIntegrationTest,
              )
              .having(
                (error) => error.reason,
                'reason',
                settings.statusTimedOut,
              ),
        ),
      );

      expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
    },
  );

  test(
    'a failing phase reports its last output with a named failure',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'litzy-ios-failure',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final script = _script(
        directory,
        'failure.dart',
        'import "dart:io"; void main() { stderr.writeln("boom"); exit(7); }',
      );

      await expectLater(
        runner.runPhase(
          settings.phasePrepareAssets,
          completionDeadline,
          <String>['dart', script.path],
        ),
        throwsA(
          isA<IosAcceptancePhaseException>()
              .having(
                (error) => error.phase,
                'phase',
                settings.phasePrepareAssets,
              )
              .having((error) => error.reason, 'reason', settings.statusFailed)
              .having((error) => error.tail, 'tail', contains('boom')),
        ),
      );
    },
  );
}
