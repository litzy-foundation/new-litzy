/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Bounded command execution for hosted iOS acceptance.
///
/// Every command carries a named phase. A deadline terminates the process and
/// its descendants, then reports the phase with the last lines the command
/// produced, so a silent step cannot wait for a job runner timeout.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';

import 'ios_acceptance_phase_exception.dart';
import 'ios_acceptance_settings.dart';

/// Runs hosted iOS commands with deadlines and machine-readable phase markers.
final class IosAcceptanceRunner {
  const IosAcceptanceRunner(this._settings);

  final IosAcceptanceSettings _settings;

  /// Streams [command] to the job log and returns its exit code.
  Future<int> runPhase(
    String phase,
    Duration timeout,
    List<String> command,
  ) async {
    final result = await _execute(phase, timeout, command, streamOutput: true);
    return result.exitCode;
  }

  /// Writes a named phase status and its retained detail to the job log.
  void report(
    String marker,
    String phase,
    String status, [
    Iterable<String>? detail,
  ]) => _report(marker, phase, status, detail);

  /// Runs [command] quietly and returns its standard output for inspection.
  Future<String> probe(
    String phase,
    Duration timeout,
    List<String> command,
  ) async {
    final result = await _execute(phase, timeout, command, streamOutput: false);
    return result.stdout;
  }

  Future<({int exitCode, String stdout, String stderr})> _execute(
    String phase,
    Duration timeout,
    List<String> command, {
    required bool streamOutput,
  }) async {
    if (command.isEmpty) {
      throw StateError('an acceptance command must not be empty');
    }
    _report(_settings.phaseStartMarker, phase, _settings.statusStarting);
    final watch = Stopwatch()..start();
    final process = await Process.start(
      command.first,
      command.skip(1).toList(),
    ).timeout(timeout);
    final stdoutText = StringBuffer();
    final stderrText = StringBuffer();
    final tail = <String>[];
    final output = Future.wait<void>(<Future<void>>[
      _consume(
        process.stdout,
        stdoutText,
        tail,
        streamOutput: streamOutput,
        isError: false,
      ),
      _consume(
        process.stderr,
        stderrText,
        tail,
        streamOutput: streamOutput,
        isError: true,
      ),
    ]);
    final remaining = timeout - watch.elapsed;
    final bounded = remaining.isNegative ? Duration.zero : remaining;
    late final int exitCode;
    try {
      exitCode = await process.exitCode.timeout(bounded);
    } on TimeoutException {
      await _terminate(process);
      try {
        await output;
      } on Object {
        // Draining the streams is best effort once the process group is killed.
      }
      final lines = tail.take(_settings.tailLines).toList(growable: false);
      _report(
        _settings.phaseTimeoutMarker,
        phase,
        _settings.statusTimedOut,
        lines,
      );
      throw IosAcceptancePhaseException(phase, _settings.statusTimedOut, lines);
    }
    await output;
    final lines = tail.take(_settings.tailLines).toList(growable: false);
    if (exitCode != 0) {
      _report(
        _settings.phaseFailedMarker,
        phase,
        _settings.statusFailed,
        lines,
      );
      throw IosAcceptancePhaseException(phase, _settings.statusFailed, lines);
    }
    _report(_settings.phaseCompleteMarker, phase, _settings.statusCompleted);
    return (
      exitCode: exitCode,
      stdout: stdoutText.toString(),
      stderr: stderrText.toString(),
    );
  }

  Future<void> _consume(
    Stream<List<int>> stream,
    StringBuffer buffer,
    List<String> tail, {
    required bool streamOutput,
    required bool isError,
  }) async {
    await stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .forEach((line) {
          buffer.writeln(line);
          tail.add(line);
          if (tail.length > _settings.tailLines) {
            tail.removeAt(0);
          }
          if (!streamOutput) return;
          if (isError) {
            stderr.writeln(line);
          } else {
            stdout.writeln(line);
          }
        });
  }

  Future<void> _terminate(Process process) async {
    if (Platform.isWindows) {
      process.kill();
      await process.exitCode.timeout(
        _settings.terminationGrace,
        onTimeout: () => -1,
      );
      return;
    }
    final pids = await _descendants(process.pid);
    for (final pid in pids.reversed) {
      _signal(pid, ProcessSignal.sigterm);
    }
    try {
      await process.exitCode.timeout(_settings.terminationGrace);
    } on TimeoutException {
      for (final pid in pids.reversed) {
        _signal(pid, ProcessSignal.sigkill);
      }
      await process.exitCode.timeout(
        _settings.terminationGrace,
        onTimeout: () => -1,
      );
    }
  }

  Future<List<int>> _descendants(int root) async {
    ProcessResult? listing;
    try {
      listing = await Process.run('ps', <String>[
        '-ax',
        '-o',
        'pid=,ppid=',
      ]).timeout(_settings.terminationGrace);
    } on TimeoutException {
      listing = null;
    }
    if (listing == null || listing.exitCode != 0) {
      return <int>[root];
    }
    final whitespace = SeparatorResources.current.pattern(
      SeparatorKeys.regexWhitespace,
    );
    final children = <int, List<int>>{};
    for (final row in const LineSplitter().convert(listing.stdout as String)) {
      final parts = row.trim().split(whitespace);
      if (parts.length < 2) continue;
      final pid = int.tryParse(parts.first);
      final parent = int.tryParse(parts.last);
      if (pid == null || parent == null) continue;
      children.putIfAbsent(parent, () => <int>[]).add(pid);
    }
    final ordered = <int>[];
    void visit(int pid) {
      for (final child in children[pid] ?? const <int>[]) {
        visit(child);
        ordered.add(child);
      }
    }

    visit(root);
    ordered.add(root);
    return ordered;
  }

  void _signal(int pid, ProcessSignal signal) {
    try {
      Process.killPid(pid, signal);
    } on Object {
      return;
    }
  }

  void _report(
    String marker,
    String phase,
    String status, [
    Iterable<String>? detail,
  ]) {
    final value = '$phase${_settings.phaseStatusSeparator}$status';
    stdout.writeln('$marker${_settings.keyValueSeparator}$value');
    if (detail == null) return;
    for (final line in detail) {
      stderr.writeln(
        '${_settings.lastOutputMarker}${_settings.keyValueSeparator}$line',
      );
    }
  }
}
