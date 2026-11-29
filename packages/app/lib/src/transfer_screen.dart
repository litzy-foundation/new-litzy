/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Local transfer surface of the Flutter client.
///
/// The user starts declarative rules here. All visible text comes from the
/// Fluent catalogue and every operation crosses the typed engine port.
library;

import 'package:material_ui/material_ui.dart';

import 'theme_config.dart';
import 'transfer_controller.dart';
import 'transfer_state.dart';

/// Form that starts folder and sync transfer rules.
final class TransferScreen extends StatelessWidget {
  /// Creates a transfer surface driven by [controller] with declarative
  /// [theme].
  const TransferScreen({
    super.key,
    required this.controller,
    required this.theme,
  });

  /// Controller that performs the typed transfer operations.
  final TransferController controller;

  /// Declarative spacing tokens shared by every Litzy surface.
  final ThemeConfig theme;

  @override
  Widget build(BuildContext context) {
    final messages = controller.messages;
    final spacing = theme.spacingUnit;
    return Scaffold(
      appBar: AppBar(title: Text(messages.transferTitle)),
      body: SafeArea(
        child: ValueListenableBuilder<TransferState>(
          valueListenable: controller.state,
          builder: (context, state, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(spacing * 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    state.message.isEmpty
                        ? messages.transferDescription
                        : state.message,
                    key: const Key('transfer.status'),
                  ),
                  SizedBox(height: spacing * 2),
                  FilledButton(
                    key: const Key('transfer.folder'),
                    onPressed: state.busy ? null : controller.runFolder,
                    child: Text(messages.transferFolderAction),
                  ),
                  SizedBox(height: spacing),
                  FilledButton(
                    key: const Key('transfer.sync'),
                    onPressed: state.busy ? null : controller.runSync,
                    child: Text(messages.transferSyncAction),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
