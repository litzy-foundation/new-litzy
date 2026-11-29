/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Prepares the generated SQL assets of the Flutter client.
///
/// A Flutter asset key that contains a parent path escapes the asset bundle,
/// so the engine files are copied into the client package before a build. The
/// engine files stay the single source of truth as required by R51 and
/// ADR-0024.
library;

import 'dart:io';

import 'package:core/core.dart';

/// Copies the standalone engine SQL resources into a client asset directory.
final class AppAssetPreparation {
  const AppAssetPreparation._();

  /// Name of the file that identifies the client package.
  static const String _packageMarker = 'lib/app.dart';

  /// Copies the schema and every statement into [packageDirectory].
  ///
  /// The operation is idempotent and fails explicitly when a source file is
  /// missing or a generated file differs from its source.
  static void run([Directory? packageDirectory]) {
    final package = packageDirectory ?? Directory.current;
    if (!File.fromUri(package.uri.resolve(_packageMarker)).existsSync()) {
      throw StateError('the client package directory is missing');
    }
    final separators = SeparatorResources.current;
    final slash = separators.text(SeparatorKeys.resourceAssetPathSeparator);
    final parent = separators.text(SeparatorKeys.uriParentPathMarker);
    final engine = separators.text(SeparatorKeys.resourceEnginePackageName);
    final assets = separators.text(SeparatorKeys.resourceAppAssetDirectory);
    final statements = separators.text(SeparatorKeys.sqlDirectoryName);
    final extension = separators.text(SeparatorKeys.sqlExtension);
    final schemaName = separators.text(SeparatorKeys.sqlSchemaName);

    final source = Directory.fromUri(
      package.uri.resolve('${<String>[parent, engine].join(slash)}$slash'),
    );
    final destination = Directory.fromUri(
      package.uri.resolve('${<String>[assets, engine].join(slash)}$slash'),
    );
    final statementSource = Directory.fromUri(
      source.uri.resolve('$statements$slash'),
    );
    final statementDestination = Directory.fromUri(
      destination.uri.resolve('$statements$slash'),
    );
    statementDestination.createSync(recursive: true);

    _copy(
      File.fromUri(source.uri.resolve(schemaName)),
      File.fromUri(destination.uri.resolve(schemaName)),
    );
    if (!statementSource.existsSync()) {
      throw StateError('the SQL statement directory is missing');
    }
    for (final entity in statementSource.listSync()) {
      if (entity is! File || !entity.path.endsWith(extension)) continue;
      final target = File.fromUri(
        statementDestination.uri.resolve(entity.uri.pathSegments.last),
      );
      _copy(entity, target);
    }
  }

  static void _copy(File source, File destination) {
    if (!source.existsSync()) {
      throw StateError('the SQL resource ${source.path} is missing');
    }
    source.copySync(destination.path);
    final expected = source.readAsBytesSync();
    final actual = destination.readAsBytesSync();
    if (expected.length != actual.length) {
      throw StateError('the generated asset ${destination.path} is incomplete');
    }
    for (var index = 0; index < expected.length; index++) {
      if (expected[index] != actual[index]) {
        throw StateError('the generated asset ${destination.path} differs');
      }
    }
  }
}
