/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable state published by the GUI list management controller.
library;

import 'package:protocol/protocol.dart';

/// Snapshot of the list management surface at one point in time.
typedef SourceListState = ({
  List<SourceDefinition> sources,
  String message,
  bool busy,
});
