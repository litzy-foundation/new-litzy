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

import 'app_page.dart';
import 'plugin_governance_controller.dart';
import 'plugin_governance_state.dart';
import 'section_card.dart';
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
    final theme = widget.theme;
    final spacing = theme.spacingUnit;
    return AppPage(
      title: messages.pluginsTitle,
      theme: theme,
      child: ValueListenableBuilder<PluginGovernanceState>(
        valueListenable: widget.controller.state,
        builder: (context, state, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                messages.pluginsDescription,
                key: const Key('plugins.description'),
                style: TextStyle(
                  fontSize: theme.bodyTextSize,
                  height: theme.bodyLineHeight,
                  color: theme.mutedTextColor,
                ),
              ),
              SizedBox(height: spacing * 2),
              if (state.message.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: spacing * 2),
                  child: Text(state.message, key: const Key('plugins.error')),
                ),
              if (state.declarations.isEmpty)
                Text(
                  messages.pluginsEmpty,
                  key: const Key('plugins.empty'),
                  style: TextStyle(
                    fontSize: theme.metaTextSize,
                    color: theme.mutedTextColor,
                  ),
                ),
              for (final declaration in state.declarations)
                Padding(
                  padding: EdgeInsets.only(bottom: spacing * 2),
                  child: _declarationCard(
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
              SizedBox(height: spacing),
              SectionCard(
                key: const Key('plugins.permitted-title'),
                theme: theme,
                title: messages.pluginsPermittedTitle,
                children: [
                  if (state.permittedCapabilities.isEmpty)
                    Text(
                      messages.pluginsPermittedEmpty,
                      key: const Key('plugins.permitted-empty'),
                      style: TextStyle(
                        fontSize: theme.metaTextSize,
                        color: theme.mutedTextColor,
                      ),
                    ),
                  for (final capability in state.permittedCapabilities)
                    Padding(
                      padding: EdgeInsets.only(bottom: spacing / 2),
                      child: Row(
                        key: Key('plugins.permitted.${capability.value}'),
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: theme.iconSize,
                            color: theme.accentColor,
                          ),
                          SizedBox(width: spacing * 1.5),
                          Expanded(
                            child: Text(
                              messages.pluginCapability(capability.value),
                              style: TextStyle(
                                fontSize: theme.bodyTextSize,
                                height: theme.bodyLineHeight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          );
        },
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
    final theme = widget.theme;
    final spacing = theme.spacingUnit;
    return SectionCard(
      key: Key('plugins.$identifier'),
      theme: theme,
      children: [
        Text(
          messages.pluginDeclaration(
            identifier: identifier,
            kind: kind,
            trust: trust,
            rules: rules,
          ),
          style: TextStyle(
            fontSize: theme.bodyTextSize,
            height: theme.bodyLineHeight,
            fontWeight: theme.titleWeight,
            color: theme.textColor,
          ),
        ),
        SizedBox(height: spacing),
        for (final capability in capabilities)
          Padding(
            padding: EdgeInsets.only(bottom: spacing / 2),
            child: Text(
              messages.pluginCapability(capability),
              key: Key('plugins.capability.$identifier.$capability'),
              style: TextStyle(
                fontSize: theme.metaTextSize,
                color: theme.mutedTextColor,
              ),
            ),
          ),
      ],
    );
  }
}
