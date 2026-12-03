/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Fake governance port used by the client widget tests.
library;

import 'package:app/app.dart';

/// Source that answers one fixed governance view and counts its reads.
final class FakePluginGovernanceSource implements PluginGovernanceSource {
  /// Creates a source that always answers [view].
  FakePluginGovernanceSource(this.view);

  /// View returned by every read.
  final PluginGovernanceView view;

  /// Number of reads requested by the surface.
  int calls = 0;

  @override
  Future<PluginGovernanceView> governance() async {
    calls++;
    return view;
  }
}
