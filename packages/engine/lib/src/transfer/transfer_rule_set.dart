/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Loads and validates declarative transfer rules from versioned YAML.
///
/// R48 and ADR-0033 require rules to observe a local folder and export verified
/// results without any destructive mailbox action. All markers and format
/// names come from the separator resource instead of Dart literals.
library;

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';
import 'package:yaml/yaml.dart';

import 'transfer_format.dart';
import 'transfer_rule.dart';
import 'transfer_rule_exception.dart';

/// Immutable set of rules loaded from one declarative catalogue.
final class TransferRuleSet {
  /// Parses [source] into a validated set of rules.
  factory TransferRuleSet.fromYaml(String source) {
    final document = loadYaml(source);
    if (document is! YamlMap || document['version'] != 1) {
      throw const TransferRuleException(
        'invalid_transfer_rule',
        'the transfer catalogue has an unsupported version',
      );
    }
    final entries = document['rules'];
    if (entries is! YamlList) {
      throw const TransferRuleException(
        'invalid_transfer_rule',
        'the transfer catalogue has no rules list',
      );
    }
    final rules = <TransferRule>[for (final entry in entries) _parse(entry)];
    return TransferRuleSet._(rules);
  }

  const TransferRuleSet._(this._rules);

  final List<TransferRule> _rules;

  /// Every validated rule in catalogue order.
  List<TransferRule> get rules => List<TransferRule>.unmodifiable(_rules);

  /// Rules that run for [trigger].
  List<TransferRule> forTrigger(TransferTrigger trigger) =>
      List<TransferRule>.unmodifiable(
        _rules.where((rule) => rule.trigger == trigger),
      );

  static TransferRule _parse(Object? value) {
    if (value is! YamlMap) {
      throw const TransferRuleException(
        'invalid_transfer_rule',
        'a transfer rule must be a mapping',
      );
    }
    final id = _text(value, 'id');
    _validateAction(value, id);
    return TransferRule(
      id: id,
      trigger: _trigger(_text(value, 'trigger'), id),
      importFormat: _importFormat(_text(value, 'import_format'), id),
      exportFormat: _exportFormat(_text(value, 'export_format'), id),
      watched: _text(value, 'watched'),
      destination: _text(value, 'destination'),
    );
  }

  static void _validateAction(YamlMap value, String id) {
    final action = value['action'];
    if (action == null || action.toString().isEmpty) return;
    final allowed = SeparatorResources.current.text(
      SeparatorKeys.transferActionImport,
    );
    if (action == allowed) return;
    final forbidden = SeparatorResources.current.strings(
      SeparatorKeys.transferForbiddenActions,
    );
    if (forbidden.contains(action)) {
      throw TransferRuleException(
        'transfer_action_forbidden',
        'rule $id requested the forbidden action $action',
      );
    }
    throw TransferRuleException(
      'transfer_action_forbidden',
      'rule $id requested an action other than $allowed',
    );
  }

  static String _text(YamlMap value, String field) {
    final result = value[field];
    if (result is! String || result.isEmpty) {
      throw TransferRuleException(
        'invalid_transfer_rule',
        'a transfer rule needs a non-empty $field',
      );
    }
    return result;
  }

  static TransferTrigger _trigger(String value, String id) {
    final resources = SeparatorResources.current;
    final folder = resources.text(SeparatorKeys.transferTriggerFolder);
    final sync = resources.text(SeparatorKeys.transferTriggerSync);
    if (value == folder) return TransferTrigger.folder;
    if (value == sync) return TransferTrigger.sync;
    throw TransferRuleException(
      'invalid_transfer_rule',
      'rule $id has an unknown trigger',
    );
  }

  static TransferFormat _importFormat(String value, String id) {
    final resources = SeparatorResources.current;
    final mbox = resources.text(SeparatorKeys.transferImportMbox);
    final maildir = resources.text(SeparatorKeys.transferImportMaildir);
    if (value == mbox) return TransferFormat.mbox;
    if (value == maildir) return TransferFormat.maildir;
    throw TransferRuleException(
      'invalid_transfer_rule',
      'rule $id has an unknown import format',
    );
  }

  static TransferFormat _exportFormat(String value, String id) {
    final resources = SeparatorResources.current;
    final mbox = resources.text(SeparatorKeys.transferExportMbox);
    final patch = resources.text(SeparatorKeys.transferExportPatch);
    if (value == mbox) return TransferFormat.mbox;
    if (value == patch) return TransferFormat.patch;
    throw TransferRuleException(
      'invalid_transfer_rule',
      'rule $id has an unknown export format',
    );
  }
}
