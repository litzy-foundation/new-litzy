/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Extracts one version entry from the changelog for GitHub release news.
///
/// R69 requires the changelog to be the single source of release news. The
/// release workflow calls this tool with the tag so a version without a
/// changelog entry cannot publish generated notes instead. R72 requires every
/// value here to come from the declarative separator resource.
library;

import 'dart:io';

import 'package:core/core.dart';

void main(List<String> arguments) {
  final values = _ReleaseNewsValues.from(SeparatorResources.current);
  final options = _parse(arguments, values);
  final version = options[values.versionOption];
  final changelog = options[values.changelogOption] ?? values.defaultChangelog;
  if (version == null || version.isEmpty) {
    throw const FormatException('a version is required');
  }
  final file = File(changelog);
  if (!file.existsSync()) {
    throw FormatException('the changelog does not exist: $changelog');
  }
  stdout.writeln(extractVersionNews(file.readAsLinesSync(), version, values));
}

String extractVersionNews(
  List<String> lines,
  String version,
  _ReleaseNewsValues values,
) {
  final normalized = version.startsWith(values.tagPrefix)
      ? version.substring(values.tagPrefix.length)
      : version;
  final heading = '${values.versionHeadingPrefix}$normalized ';
  final start = lines.indexWhere((line) => line.startsWith(heading));
  if (start < 0) {
    throw FormatException('the changelog has no entry for $version');
  }
  final end = lines.indexWhere(
    (line) => line.startsWith(values.sectionHeadingPrefix),
    start + 1,
  );
  final section = lines
      .sublist(start, end < 0 ? lines.length : end)
      .join(TextTokens.lineFeed)
      .trim();
  if (section.isEmpty) {
    throw FormatException('the changelog entry for $version is empty');
  }
  return section;
}

Map<String, String> _parse(List<String> arguments, _ReleaseNewsValues values) {
  final options = <String, String>{};
  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    if (!argument.startsWith(values.optionPrefix)) {
      throw FormatException('unexpected argument: $argument');
    }
    final name = argument.substring(values.optionPrefixLength);
    if (name != values.versionOption && name != values.changelogOption) {
      throw FormatException('unknown option: $argument');
    }
    if (index + 1 >= arguments.length) {
      throw FormatException('the option $argument needs a value');
    }
    options[name] = arguments[++index];
  }
  return options;
}

final class _ReleaseNewsValues {
  const _ReleaseNewsValues._(
    this.versionOption,
    this.changelogOption,
    this.defaultChangelog,
    this.versionHeadingPrefix,
    this.sectionHeadingPrefix,
    this.tagPrefix,
    this.optionPrefix,
    this.optionPrefixLength,
  );

  factory _ReleaseNewsValues.from(SeparatorResources resources) {
    return _ReleaseNewsValues._(
      resources.text(SeparatorKeys.versionNewsVersionOption),
      resources.text(SeparatorKeys.versionNewsChangelogOption),
      resources.text(SeparatorKeys.versionNewsDefaultChangelog),
      resources.text(SeparatorKeys.versionNewsVersionHeadingPrefix),
      resources.text(SeparatorKeys.versionNewsSectionHeadingPrefix),
      resources.text(SeparatorKeys.versionNewsTagPrefix),
      resources.text(SeparatorKeys.cliOptionPrefix),
      resources.integer(SeparatorKeys.cliOptionPrefixLength),
    );
  }

  final String versionOption;
  final String changelogOption;
  final String defaultChangelog;
  final String versionHeadingPrefix;
  final String sectionHeadingPrefix;
  final String tagPrefix;
  final String optionPrefix;
  final int optionPrefixLength;
}
