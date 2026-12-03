/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Locates the declarative plugin governance resources of an installation.
///
/// ADR-0048 reaches plugin governance through the typed engine contract, so the
/// engine needs one place that answers where its schema and catalogue live. A
/// checkout is searched through the declarative parent prefixes, and a client
/// that bundles the same texts installs them before any request arrives.
library;

import 'dart:io';

import 'package:core/core.dart';

/// Reads the installed or workspace plugin governance resources.
final class PluginResources {
  const PluginResources._();

  static String? _installedSchema;
  static String? _installedCatalogue;

  /// Makes [schema] and [catalogue] the resources used by every engine isolate.
  static void install({required String schema, required String catalogue}) {
    _installedSchema = schema;
    _installedCatalogue = catalogue;
  }

  /// Restores workspace lookup of both plugin resources.
  static void clear() {
    _installedSchema = null;
    _installedCatalogue = null;
  }

  /// Text of the active plugin governance schema.
  static String get schemaSource =>
      _installedSchema ?? _readWorkspace(SeparatorKeys.pluginSchemaFileName);

  /// Text of the active plugin declaration catalogue.
  static String get catalogueSource =>
      _installedCatalogue ??
      _readWorkspace(SeparatorKeys.pluginCatalogueFileName);

  static String _readWorkspace(List<String> fileNameKey) {
    final resources = SeparatorResources.current;
    final separator = resources.text(SeparatorKeys.resourcePathPosixSeparator);
    final relative = <String>[
      resources.text(SeparatorKeys.resourceDataDirectory),
      resources.text(SeparatorKeys.pluginDataDirectory),
      resources.text(fileNameKey),
    ].join(separator);
    for (final parent in resources.strings(SeparatorKeys.resourceParents)) {
      final resolved = File.fromUri(Uri.base.resolve('$parent$relative'));
      if (resolved.existsSync()) return resolved.readAsStringSync();
      final local = File('$parent$relative');
      if (local.existsSync()) return local.readAsStringSync();
    }
    throw StateError('$relative is missing from the workspace');
  }
}
