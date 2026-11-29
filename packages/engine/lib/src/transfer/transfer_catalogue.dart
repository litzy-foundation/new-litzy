/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Locates the declarative transfer catalogue in a checkout or a client bundle.
library;

import 'dart:io';

import 'package:core/core.dart';

import 'transfer_rule_set.dart';

/// Reads one installed or workspace transfer rule catalogue.
final class TransferCatalogue {
  const TransferCatalogue._();

  static String? _installed;

  /// Makes [source] the catalogue used by every engine isolate.
  static void install(String source) => _installed = source;

  /// Restores workspace lookup of the transfer catalogue.
  static void clear() => _installed = null;

  /// Loads and validates the active transfer catalogue.
  static TransferRuleSet load() => TransferRuleSet.fromYaml(source);

  /// Text of the active transfer catalogue.
  static String get source {
    final installed = _installed;
    if (installed != null) return installed;
    final resources = SeparatorResources.current;
    final separator = resources.text(SeparatorKeys.resourcePathPosixSeparator);
    final relative =
        'data$separator'
        'rulesets$separator'
        '${resources.text(SeparatorKeys.transferResourceFileName)}';
    for (final parent in resources.strings(SeparatorKeys.resourceParents)) {
      final candidate = File.fromUri(Uri.base.resolve('$parent$relative'));
      if (candidate.existsSync()) return candidate.readAsStringSync();
      final local = File('$parent$relative');
      if (local.existsSync()) return local.readAsStringSync();
    }
    throw StateError('the transfer catalogue is missing from the workspace');
  }
}
