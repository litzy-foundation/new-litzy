/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';

import 'app_bundle.dart';

/// Read-only recipient preview for the composer reserved by ADR-0020.
///
/// R91 pins the preview under the conversation as a bordered bar, so the
/// recipient of a future reply is visible without a shipping compose flow.
final class ComposerPreview extends StatelessWidget {
  /// Creates a preview with the declarative [bundle].
  const ComposerPreview({
    super.key,
    required this.to,
    required this.cc,
    required this.bundle,
  });

  /// Address that would receive a future reply.
  final String to;

  /// Localized word shown when the Cc list is empty.
  final String cc;

  /// Declarative messages, tokens and measurements.
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final layout = bundle.layout;
    final spacing = theme.spacingUnit;
    return Container(
      height: layout.composerHeight.toDouble(),
      padding: EdgeInsets.symmetric(horizontal: spacing * 2),
      decoration: BoxDecoration(
        color: theme.surfaceAltColor,
        border: Border(
          top: BorderSide(
            color: theme.borderColor,
            width: layout.dividerWidth.toDouble(),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.edit_outlined,
            size: theme.iconSize,
            color: theme.mutedTextColor,
          ),
          SizedBox(width: spacing * 1.5),
          Expanded(
            child: Text(
              bundle.messages.composerPreview(to, cc),
              style: TextStyle(
                fontSize: theme.metaTextSize,
                color: theme.mutedTextColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
