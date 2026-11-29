/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:app/app.dart';
import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/app_asset_preparation.dart';
import 'app_test_helpers.dart';

void main() {
  initializeAppTests();

  test('prepared assets load the engine schema and every statement', () async {
    AppAssetPreparation.run();
    final separators = SeparatorResources.current;
    final packages = separators.text(
      SeparatorKeys.resourcePackageDirectoryName,
    );
    final engine = separators.text(SeparatorKeys.resourceEnginePackageName);
    final root = litzyRoot();
    final schemaName = separators.text(SeparatorKeys.sqlSchemaName);
    final schema = File(
      '${root.path}${Platform.pathSeparator}$packages'
      '${Platform.pathSeparator}$engine${Platform.pathSeparator}$schemaName',
    ).readAsStringSync();
    expect(await rootBundle.loadString(AppAssetKeys.sqlSchema), schema);

    for (final key in SqlKeys.values) {
      final expected = File(
        '${root.path}${Platform.pathSeparator}$packages'
        '${Platform.pathSeparator}$engine'
        '${Platform.pathSeparator}${separators.text(SeparatorKeys.sqlDirectoryName)}'
        '${Platform.pathSeparator}$key',
      ).readAsStringSync();
      expect(
        await rootBundle.loadString(AppAssetKeys.sqlStatement(key)),
        expected,
      );
    }
    final parent = separators.text(SeparatorKeys.uriParentPathMarker);
    expect(AppAssetKeys.sqlSchema.contains(parent), isFalse);
  });

  test('preparation reports a missing engine schema explicitly', () {
    final package = Directory.systemTemp.createTempSync('litzy_assets_');
    addTearDown(() => package.deleteSync(recursive: true));
    final marker = File.fromUri(package.uri.resolve('lib/app.dart'))
      ..createSync(recursive: true);
    marker.writeAsStringSync('');
    expect(
      () => AppAssetPreparation.run(package),
      throwsA(
        isA<StateError>().having(
          (error) => error.toString(),
          'message',
          contains('schema.sql'),
        ),
      ),
    );
  });
}
