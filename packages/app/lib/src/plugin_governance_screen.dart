/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Plugin governance surface of the Flutter client.
///
/// The screen lists the validated declarations and the permitted capabilities
/// served by the engine, and it offers no action: governance is read-only, as
/// R19, R22 and ADR-0048 require. Every visible sentence comes from the Fluent
/// catalogue.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'plugin_governance_controller.dart';
import 'plugin_governance_state.dart';
import 'theme_config.dart';

/// Read-only surface over the declared plugins of this installation.
final class PluginGovernanceScreen extends StatefulWidget {
  /// Creates a governance surface driven by [controller] and [theme].
  const PluginGovernanceScreen({
    super.key,
    required this.controller,
    required this.theme,
  });

  /// Controller that reads the governed surface.
  final PluginGovernanceController controller;

  /// Declarative spacing and radius tokens shared by every surface.
  final ThemeConfig theme;

  @override
  State<PluginGovernanceScreen> createState() => _PluginGovernanceScreenState();
}

final class _PluginGovernanceScreenState extends State<PluginGovernanceScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.controller.messages;
    final spacing = widget.theme.spacingUnit;
    return Scaffold(
      appBar: AppBar(title: Text(messages.pluginsTitle)),
      body: SafeArea(
        child: ValueListenableBuilder<PluginGovernanceState>(
          valueListenable: widget.controller.state,
          builder: (context, state, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(spacing * 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    messages.pluginsDescription,
                    key: const Key('plugins.description'),
                  ),
                  SizedBox(height: spacing * 2),
                  if (state.message.isNotEmpty)
                    Text(state.message, key: const Key('plugins.error')),
                  if (state.declarations.isEmpty)
                    Text(
                      messages.pluginsEmpty,
                      key: const Key('plugins.empty'),
                    ),
                  ...state.declarations.map(
                    (declaration) => _declarationCard(
                      identifier: declaration.identifier,
                      kind: declaration.kind.value,
                      trust: declaration.trustMode.value,
                      rules: declaration.ruleReference,
                      capabilities: [
                        for (final capability in declaration.capabilities)
                          capability.value,
                      ],
                    ),
                  ),
                  SizedBox(height: spacing * 2),
                  Text(
                    messages.pluginsPermittedTitle,
                    key: const Key('plugins.permitted-title'),
                  ),
                  SizedBox(height: spacing),
                  if (state.permittedCapabilities.isEmpty)
                    Text(
                      messages.pluginsPermittedEmpty,
                      key: const Key('plugins.permitted-empty'),
                    ),
                  for (final capability in state.permittedCapabilities)
                    Text(
                      messages.pluginCapability(capability.value),
                      key: Key('plugins.permitted.${capability.value}'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _declarationCard({
    required String identifier,
    required String kind,
    required String trust,
    required String rules,
    required List<String> capabilities,
  }) {
    final messages = widget.controller.messages;
    final spacing = widget.theme.spacingUnit;
    return Card(
      key: Key('plugins.$identifier'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.theme.cardRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              messages.pluginDeclaration(
                identifier: identifier,
                kind: kind,
                trust: trust,
                rules: rules,
              ),
            ),
            SizedBox(height: spacing),
            for (final capability in capabilities)
              Text(
                messages.pluginCapability(capability),
                key: Key('plugins.capability.$identifier.$capability'),
              ),
          ],
        ),
      ),
    );
  }
}
