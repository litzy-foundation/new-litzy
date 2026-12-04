/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';

import 'app_bundle.dart';
import 'channel_pane.dart';
import 'reading_controller.dart';
import 'reading_stage.dart';
import 'thread_pane.dart';
import 'topic_pane.dart';

/// Single-pane navigation stack used on narrow windows and mobile devices.
///
/// R91 keeps the localized back action in a declared bar, so the stack has the
/// same chrome as the desktop panes instead of a bare text button.
final class MobileReadingView extends StatelessWidget {
  /// Creates the mobile layout over one [controller].
  const MobileReadingView({
    super.key,
    required this.controller,
    required this.bundle,
  });

  /// Controller that drives stack navigation.
  final ReadingController controller;

  /// Declarative resources used by the panes.
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final theme = bundle.theme;
    final layout = bundle.layout;
    final spacing = theme.spacingUnit;
    final divider = layout.dividerWidth.toDouble();
    return Column(
      children: [
        if (state.stage != ReadingStage.channels)
          Container(
            height: layout.headerHeight.toDouble(),
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.symmetric(horizontal: spacing),
            decoration: BoxDecoration(
              color: theme.surfaceAltColor,
              border: Border(
                bottom: BorderSide(color: theme.borderColor, width: divider),
              ),
            ),
            child: TextButton.icon(
              key: const Key('reading.back'),
              onPressed: controller.back,
              icon: Icon(Icons.arrow_back, size: theme.iconSize),
              label: Text(bundle.messages.backAction),
            ),
          ),
        Expanded(
          child: switch (state.stage) {
            ReadingStage.channels => ChannelPane(
              controller: controller,
              bundle: bundle,
            ),
            ReadingStage.topics => TopicPane(
              controller: controller,
              bundle: bundle,
            ),
            ReadingStage.conversation => ThreadPane(
              controller: controller,
              bundle: bundle,
            ),
          },
        ),
      ],
    );
  }
}
