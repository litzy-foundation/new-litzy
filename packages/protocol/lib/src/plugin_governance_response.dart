/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Reports every governed plugin declaration and the permitted capabilities.
///
/// The response carries metadata only: no executable code, secret or write
/// capability crosses the in-process bus, as R48 and ADR-0011 require.
final class PluginGovernanceResponse extends LmlpResponse {
  /// Creates a response with the declarations and permitted capabilities.
  PluginGovernanceResponse(
    super.id,
    List<PluginDeclaration> declarations,
    List<PluginCapability> permittedCapabilities,
  ) : declarations = List<PluginDeclaration>.unmodifiable(declarations),
      permittedCapabilities = List<PluginCapability>.unmodifiable(
        permittedCapabilities,
      );

  /// Every validated declaration in catalogue order.
  final List<PluginDeclaration> declarations;

  /// Capabilities this installation permits after the forbidden writes.
  final List<PluginCapability> permittedCapabilities;
}
