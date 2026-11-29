/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Injected settings used by compiled GUI binary acceptance.
///
/// A CI job builds the binary for its own target and supplies the path through
/// this key, so the test never depends on a fixed developer path.
library;

/// Environment keys read by the compiled GUI acceptance tests.
final class BinaryTestEnvironment {
  const BinaryTestEnvironment._();

  /// Path of the GUI executable built for the current target.
  static const String guiBinaryPath = 'LITZY_GUI_BINARY';
}
