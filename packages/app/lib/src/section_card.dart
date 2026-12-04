/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Raised card that groups one section of a secondary surface.
///
/// R91 gives setup, lists, plugins and settings the same raised card so a
/// section reads as one quiet group drawn from the theme tokens.
library;

import 'package:material_ui/material_ui.dart';

import 'theme_config.dart';

/// Grouped section inside a page, drawn as a raised card.
final class SectionCard extends StatelessWidget {
  /// Creates a card with an optional [title] over [children].
  const SectionCard({
    super.key,
    required this.theme,
    required this.children,
    this.title,
  });

  /// Declarative tokens shared by every Litzy surface.
  final ThemeConfig theme;

  /// Content of the section.
  final List<Widget> children;

  /// Optional localized section label.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacingUnit;
    final label = title;
    return Card(
      color: theme.raisedSurfaceColor,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.cardRadius),
        side: BorderSide(color: theme.borderColor),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null) ...[
              Text(
                label,
                style: TextStyle(
                  fontSize: theme.metaTextSize,
                  fontWeight: theme.titleWeight,
                  letterSpacing: theme.labelLetterSpacing,
                  color: theme.mutedTextColor,
                ),
              ),
              SizedBox(height: spacing * 1.5),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}
