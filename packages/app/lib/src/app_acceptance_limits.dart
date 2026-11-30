/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Deadlines for compiled-client acceptance phases.
///
/// The value is read from the versioned separator resource so a test and the
/// compiled client use the same bound, as required by R57 and ADR-0045.
library;

import 'package:core/core.dart';
import 'package:flutter/services.dart';

import 'app_asset_keys.dart';

/// Bounds every await that can stall during compiled-client acceptance.
final class AppAcceptanceLimits {
  const AppAcceptanceLimits._();

  /// Loads the phase deadline from [bundle], or from the root asset bundle.
  ///
  /// A packaged client has no developer workspace, so the resource is read
  /// from the assets and installed before any tracker reads a named phase.
  static Future<Duration> load([AssetBundle? bundle]) async {
    final source = await (bundle ?? rootBundle).loadString(
      AppAssetKeys.separators,
    );
    final resources = SeparatorResources.fromYaml(source);
    SeparatorResources.install(resources);
    return of(resources);
  }

  /// Returns the deadline stored in [resources].
  static Duration of(SeparatorResources resources) => Duration(
    milliseconds: resources.integer(SeparatorKeys.appAcceptanceTimeout),
  );
}
