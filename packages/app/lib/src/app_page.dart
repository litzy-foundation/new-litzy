/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Shared page frame for the setup, list, plugin and settings surfaces.
///
/// R91 keeps one declared identity on every screen, so these surfaces share a
/// header, a bounded reading width and the same padding instead of each one
/// choosing its own geometry.
library;

import 'package:material_ui/material_ui.dart';

import 'theme_config.dart';

/// Scrollable page with the declared header and content width.
final class AppPage extends StatelessWidget {
  /// Creates a page titled [title] with the given [theme] tokens.
  const AppPage({
    super.key,
    required this.title,
    required this.theme,
    required this.child,
    this.maxWidth,
  });

  /// Localized title shown in the application header.
  final String title;

  /// Declarative tokens shared by every Litzy surface.
  final ThemeConfig theme;

  /// Content of the page.
  final Widget child;

  /// Optional width that overrides the declared page width.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacingUnit;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing * 3),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth ?? theme.pageMaxWidth,
              ),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
