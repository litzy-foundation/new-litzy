/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Material theme derived from the declarative Quiet Workshop tokens.
///
/// R91 makes one declared identity the source of every surface, so this class
/// turns `ThemeConfig` into the theme the whole client uses instead of leaving
/// the look to Material defaults. No colour, size or weight is written here.
library;

import 'package:material_ui/material_ui.dart';

import 'theme_config.dart';

/// Builds the client theme from the declarative tokens.
final class LitzyTheme {
  const LitzyTheme._();

  /// Returns the theme derived from [tokens].
  static ThemeData build(ThemeConfig tokens) {
    final scheme = ColorScheme.fromSeed(seedColor: tokens.accentColor).copyWith(
      primary: tokens.accentColor,
      onPrimary: tokens.raisedSurfaceColor,
      secondary: tokens.accentSoftColor,
      onSecondary: tokens.textColor,
      surface: tokens.surfaceColor,
      onSurface: tokens.textColor,
      outline: tokens.borderColor,
      outlineVariant: tokens.borderColor,
    );
    final textTheme = TextTheme(
      headlineSmall: TextStyle(
        fontSize: tokens.displayTextSize,
        fontWeight: tokens.titleWeight,
        color: tokens.textColor,
      ),
      titleMedium: TextStyle(
        fontSize: tokens.titleTextSize,
        fontWeight: tokens.titleWeight,
        height: tokens.bodyLineHeight,
        color: tokens.textColor,
      ),
      bodyMedium: TextStyle(
        fontSize: tokens.bodyTextSize,
        height: tokens.bodyLineHeight,
        color: tokens.textColor,
      ),
      bodySmall: TextStyle(
        fontSize: tokens.metaTextSize,
        color: tokens.mutedTextColor,
      ),
      labelSmall: TextStyle(
        fontSize: tokens.metaTextSize,
        fontWeight: tokens.titleWeight,
        letterSpacing: tokens.labelLetterSpacing,
        color: tokens.mutedTextColor,
      ),
    );
    return ThemeData(
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      scaffoldBackgroundColor: tokens.surfaceColor,
      colorScheme: scheme,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: tokens.mutedTextColor),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surfaceAltColor,
        foregroundColor: tokens.textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: tokens.titleTextSize,
          fontWeight: tokens.titleWeight,
          color: tokens.textColor,
        ),
        iconTheme: IconThemeData(color: tokens.mutedTextColor),
      ),
      cardTheme: CardThemeData(
        color: tokens.raisedSurfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          side: BorderSide(color: tokens.borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          borderSide: BorderSide(color: tokens.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          borderSide: BorderSide(
            color: tokens.accentColor,
            width: tokens.focusWidth,
          ),
        ),
      ),
    );
  }
}
