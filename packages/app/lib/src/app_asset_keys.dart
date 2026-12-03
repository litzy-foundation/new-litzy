/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Asset keys for the declarative files loaded by the Flutter client.
library;

import 'package:core/core.dart';

/// Keys identifying declarative resources in the application asset bundle.
final class AppAssetKeys {
  const AppAssetKeys._();

  /// Fluent messages under `data/l10n`.
  static const String messages = 'data/l10n/en.ftl';

  /// Adaptive layout values under `data/ui`.
  static const String layout = 'data/ui/layout.yaml';

  /// Theme tokens under `data/ui`.
  static const String theme = 'data/ui/theme.yaml';

  /// Subject markers under `data/ui`.
  static const String subjectMarkers = 'data/ui/subject_markers.yaml';

  /// Local profile defaults under `data/app`.
  static const String profile = 'data/app/profile.yaml';

  /// Structural separators and markers under `data/format`.
  static const String separators = 'data/format/separators.yaml';

  /// Declarative transfer rules under `data/rulesets`.
  static const String transferRules = 'data/rulesets/transfer.yaml';

  /// Declarative plugin governance schema under `data/plugins`.
  static String get pluginSchema =>
      _pluginResource(SeparatorKeys.pluginSchemaFileName);

  /// Declarative plugin declaration catalogue under `data/plugins`.
  static String get pluginCatalogue =>
      _pluginResource(SeparatorKeys.pluginCatalogueFileName);

  static String _pluginResource(List<String> fileNameKey) {
    final separators = SeparatorResources.current;
    final slash = separators.text(SeparatorKeys.resourceAssetPathSeparator);
    return <String>[
      separators.text(SeparatorKeys.resourceDataDirectory),
      separators.text(SeparatorKeys.pluginDataDirectory),
      separators.text(fileNameKey),
    ].join(slash);
  }

  /// Generated copy of the engine schema inside the client asset bundle.
  static String get sqlSchema {
    final separators = SeparatorResources.current;
    final slash = separators.text(SeparatorKeys.resourceAssetPathSeparator);
    return <String>[
      separators.text(SeparatorKeys.resourceAppAssetDirectory),
      separators.text(SeparatorKeys.resourceEnginePackageName),
      separators.text(SeparatorKeys.sqlSchemaName),
    ].join(slash);
  }

  /// Generated copy of a standalone statement inside the client asset bundle.
  static String sqlStatement(String key) {
    final separators = SeparatorResources.current;
    final slash = separators.text(SeparatorKeys.resourceAssetPathSeparator);
    return <String>[
      separators.text(SeparatorKeys.resourceAppAssetDirectory),
      separators.text(SeparatorKeys.resourceEnginePackageName),
      separators.text(SeparatorKeys.sqlDirectoryName),
      key,
    ].join(slash);
  }
}
