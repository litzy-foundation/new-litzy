/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Extracts one version entry from the changelog for GitHub release news.
///
/// R69 requires the changelog to be the single source of release news. The
/// release workflow calls this tool with the tag so a version without a
/// changelog entry cannot publish generated notes instead.
library;

import 'dart:io';

const String _versionOption = 'version';
const String _changelogOption = 'changelog';
const String _defaultChangelog = 'CHANGELOG.md';
const String _versionHeadingPrefix = '## Version ';
const String _sectionHeadingPrefix = '## ';
const String _tagPrefix = 'v';

void main(List<String> arguments) {
  final options = _parse(arguments);
  final version = options[_versionOption];
  final changelog = options[_changelogOption] ?? _defaultChangelog;
  if (version == null || version.isEmpty) {
    throw const FormatException('a version is required');
  }
  final file = File(changelog);
  if (!file.existsSync()) {
    throw FormatException('the changelog does not exist: $changelog');
  }
  stdout.writeln(extractVersionNews(file.readAsLinesSync(), version));
}

String extractVersionNews(List<String> lines, String version) {
  final normalized = version.startsWith(_tagPrefix)
      ? version.substring(_tagPrefix.length)
      : version;
  final heading = '$_versionHeadingPrefix$normalized ';
  final start = lines.indexWhere((line) => line.startsWith(heading));
  if (start < 0) {
    throw FormatException('the changelog has no entry for $version');
  }
  final end = lines.indexWhere(
    (line) => line.startsWith(_sectionHeadingPrefix),
    start + 1,
  );
  final section = lines
      .sublist(start, end < 0 ? lines.length : end)
      .join('\n')
      .trim();
  if (section.isEmpty) {
    throw FormatException('the changelog entry for $version is empty');
  }
  return section;
}

Map<String, String> _parse(List<String> arguments) {
  final options = <String, String>{};
  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    if (!argument.startsWith('--')) {
      throw FormatException('unexpected argument: $argument');
    }
    final name = argument.substring(2);
    if (name != _versionOption && name != _changelogOption) {
      throw FormatException('unknown option: $argument');
    }
    if (index + 1 >= arguments.length) {
      throw FormatException('the option $argument needs a value');
    }
    options[name] = arguments[++index];
  }
  return options;
}
