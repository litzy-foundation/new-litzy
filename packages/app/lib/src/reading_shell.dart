/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';

import 'app_bundle.dart';
import 'desktop_reading_view.dart';
import 'error_banner.dart';
import 'layout_resolver.dart';
import 'mobile_reading_view.dart';
import 'reading_controller.dart';
import 'reading_layout.dart';

/// Chooses the adaptive layout and shows a localized failure banner.
///
/// R91 gives the client one declared header: the application name, the local
/// actions and a divider drawn from the layout tokens. The actions keep their
/// stable keys so the CLI-equivalent surfaces stay reachable on every target.
final class ReadingShell extends StatelessWidget {
  /// Creates a shell over immutable [state].
  const ReadingShell({
    super.key,
    required this.controller,
    required this.bundle,
    this.onManageSources,
    this.onManageTransfers,
    this.onManagePlugins,
    required this.onManageSettings,
  });

  /// Controller that publishes reading state and handles navigation.
  final ReadingController controller;

  /// Declarative resources used by the reading panes.
  final AppBundle bundle;

  /// Called with the shell context when the user opens list management.
  final void Function(BuildContext context)? onManageSources;

  /// Called with the shell context when the user opens local transfer.
  final void Function(BuildContext context)? onManageTransfers;

  /// Called with the shell context when the user opens plugin governance.
  final void Function(BuildContext context)? onManagePlugins;

  /// Called with the shell context when the user opens settings.
  final void Function(BuildContext context) onManageSettings;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final layout = bundle.layout;
    final divider = layout.dividerWidth.toDouble();
    return Scaffold(
      appBar: AppBar(
        title: Text(bundle.messages.appTitle),
        actions: [
          if (onManageTransfers != null)
            IconButton(
              key: const Key('open.transfers'),
              onPressed: () => onManageTransfers!(context),
              tooltip: bundle.messages.transferOpenAction,
              icon: const Icon(Icons.swap_horiz),
            ),
          if (onManageSources != null)
            IconButton(
              key: const Key('open.sources'),
              onPressed: () => onManageSources!(context),
              tooltip: bundle.messages.sourcesOpenAction,
              icon: const Icon(Icons.list_alt),
            ),
          if (onManagePlugins != null)
            IconButton(
              key: const Key('open.plugins'),
              onPressed: () => onManagePlugins!(context),
              tooltip: bundle.messages.pluginsOpenAction,
              icon: const Icon(Icons.extension),
            ),
          IconButton(
            key: const Key('open.settings'),
            onPressed: () => onManageSettings(context),
            tooltip: bundle.messages.settingsOpenAction,
            icon: const Icon(Icons.settings_outlined),
          ),
          SizedBox(width: layout.cardPadding.toDouble()),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(divider),
          child: Divider(height: divider, thickness: divider),
        ),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final state = controller.state;
          return LayoutBuilder(
            builder: (context, constraints) {
              final resolved = LayoutResolver(bundle.layout)
                  .resolve(constraints.maxWidth);
              return Column(
                children: [
                  if (state.errorMessage != null)
                    ErrorBanner(
                      message: state.errorMessage!,
                      padding: theme.spacingUnit * 2,
                    ),
                  Expanded(
                    child: switch (resolved) {
                      ReadingLayout.desktop => DesktopReadingView(
                        controller: controller,
                        bundle: bundle,
                      ),
                      ReadingLayout.mobile => MobileReadingView(
                        controller: controller,
                        bundle: bundle,
                      ),
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
