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
final class ReadingShell extends StatelessWidget {
  /// Creates a shell over immutable reading [state].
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
    return Scaffold(
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onManageTransfers != null)
            FloatingActionButton(
              key: const Key('open.transfers'),
              heroTag: 'transfers',
              onPressed: () => onManageTransfers!(context),
              tooltip: bundle.messages.transferOpenAction,
              child: const Icon(Icons.swap_horiz),
            ),
          if (onManageSources != null)
            FloatingActionButton(
              key: const Key('open.sources'),
              heroTag: 'sources',
              onPressed: () => onManageSources!(context),
              tooltip: bundle.messages.sourcesOpenAction,
              child: const Icon(Icons.list_alt),
            ),
          if (onManagePlugins != null)
            FloatingActionButton(
              key: const Key('open.plugins'),
              heroTag: 'plugins',
              onPressed: () => onManagePlugins!(context),
              tooltip: bundle.messages.pluginsOpenAction,
              child: const Icon(Icons.extension),
            ),
          FloatingActionButton(
            key: const Key('open.settings'),
            heroTag: 'settings',
            onPressed: () => onManageSettings(context),
            tooltip: bundle.messages.settingsOpenAction,
            child: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final state = controller.state;
          return LayoutBuilder(
            builder: (context, constraints) {
              final layout = LayoutResolver(bundle.layout)
                  .resolve(constraints.maxWidth);
              return Column(
                children: [
                  if (state.errorMessage != null)
                    ErrorBanner(
                      message: state.errorMessage!,
                      padding: bundle.layout.cardPadding.toDouble(),
                    ),
                  Expanded(
                    child: switch (layout) {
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
