/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Declarative resources installed before the client opens a profile.
///
/// A packaged client has no developer workspace, so it reads the separator
/// resource, every standalone SQL file, the transfer catalogue and the plugin
/// governance resources from its asset bundle. Loading them once here lets
/// both the UI isolate and the engine isolate use the same texts, as required
/// by R48, R51, R57, ADR-0024 and ADR-0048.
library;

import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:flutter/services.dart';

import 'app_asset_keys.dart';

/// Immutable resource sources needed to start the real engine.
final class AppStartupResources {
  /// Creates a startup snapshot from resource text already loaded.
  const AppStartupResources({
    required this.separatorSource,
    required this.sqlResources,
    required this.transferSource,
    required this.pluginSchemaSource,
    required this.pluginCatalogueSource,
  });

  /// Reads every startup resource from [bundle], or from the root bundle.
  ///
  /// The separator resource is installed before any asset key is derived from
  /// it. The loaded texts are installed in the current isolate, and the
  /// separator source is passed to the engine isolate when it is started.
  static Future<AppStartupResources> load([AssetBundle? bundle]) async {
    final selected = bundle ?? rootBundle;
    final separatorSource = await selected.loadString(AppAssetKeys.separators);
    final separators = SeparatorResources.fromYaml(separatorSource);
    SeparatorResources.install(separators);
    final transferSource = await selected.loadString(
      AppAssetKeys.transferRules,
    );
    TransferCatalogue.install(transferSource);
    final pluginSchemaSource = await selected.loadString(
      AppAssetKeys.pluginSchema,
    );
    final pluginCatalogueSource = await selected.loadString(
      AppAssetKeys.pluginCatalogue,
    );
    PluginResources.install(
      schema: pluginSchemaSource,
      catalogue: pluginCatalogueSource,
    );
    final statements = <String, String>{};
    for (final key in SqlKeys.values) {
      statements[key] = await selected.loadString(
        AppAssetKeys.sqlStatement(key),
      );
    }
    final schema = await selected.loadString(AppAssetKeys.sqlSchema);
    final sql = SqlResourceSet.fromTexts(
      schema: schema,
      statements: statements,
    );
    if (!sql.containsEveryDeclaredKey) {
      throw StateError('the SQL asset bundle is missing a declared key');
    }
    SqlResourceInstaller.install(sql);
    return AppStartupResources(
      separatorSource: separatorSource,
      sqlResources: sql,
      transferSource: transferSource,
      pluginSchemaSource: pluginSchemaSource,
      pluginCatalogueSource: pluginCatalogueSource,
    );
  }

  /// Text of the versioned separator resource.
  final String separatorSource;

  /// Complete snapshot of the standalone SQL resources.
  final SqlResourceSet sqlResources;

  /// Text of the declarative transfer rule catalogue.
  final String transferSource;

  /// Text of the declarative plugin governance schema.
  final String pluginSchemaSource;

  /// Text of the declarative plugin declaration catalogue.
  final String pluginCatalogueSource;
}
