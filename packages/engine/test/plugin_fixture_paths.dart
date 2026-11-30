/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Reads versioned plugin governance fixtures used by engine tests.
library;

import 'dart:io';

import 'fixture_paths.dart';

/// Text of the plugin fixture named by [name] under `data/plugins/fixtures`.
String pluginFixtureText(String name) =>
    File.fromUri(litzyRoot().uri.resolve('data/plugins/fixtures/$name'))
        .readAsStringSync();
