/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'app_asset_keys.dart';
import 'configuration_exception.dart';

/// Declarative Quiet Workshop tokens used by every Litzy surface.
///
/// ADR-0026 requires one token file for all targets, so widgets refer to these
/// values instead of literal colours, sizes or motion durations. R91 extends
/// the file with the type scale and the surface colours of the redesign, and
/// every token is still parsed here so no widget owns a visual value.
final class ThemeConfig {
  /// Creates theme tokens with the given [values].
  const ThemeConfig({
    required this.styleName,
    required this.monospaceFont,
    required this.surfaceColor,
    required this.surfaceAltColor,
    required this.raisedSurfaceColor,
    required this.selectedSurfaceColor,
    required this.textColor,
    required this.mutedTextColor,
    required this.accentColor,
    required this.accentSoftColor,
    required this.borderColor,
    required this.diffColor,
    required this.quoteColor,
    required this.displayTextSize,
    required this.titleTextSize,
    required this.bodyTextSize,
    required this.metaTextSize,
    required this.titleWeight,
    required this.bodyLineHeight,
    required this.labelLetterSpacing,
    required this.iconSize,
    required this.spacingUnit,
    required this.cardRadius,
    required this.pageMaxWidth,
    required this.formMaxWidth,
    required this.bodyTextScale,
    required this.focusWidth,
    required this.reducedMotion,
  });

  /// Reads theme tokens from [bundle], or from the root asset bundle.
  static Future<ThemeConfig> load([AssetBundle? bundle]) async {
    final selected = bundle ?? rootBundle;
    final source = await selected.loadString(AppAssetKeys.theme);
    return ThemeConfig.fromYaml(source);
  }

  /// Parses a versioned theme document.
  factory ThemeConfig.fromYaml(String source) {
    final document = loadYaml(source);
    if (document is! YamlMap || document['version'] != 1) {
      throw const ConfigurationException('version', 'is not supported');
    }
    return ThemeConfig(
      styleName: _string(document, 'style_name'),
      monospaceFont: _string(document, 'monospace_font'),
      surfaceColor: _color(document, 'surface_color'),
      surfaceAltColor: _color(document, 'surface_alt_color'),
      raisedSurfaceColor: _color(document, 'raised_surface_color'),
      selectedSurfaceColor: _color(document, 'selected_surface_color'),
      textColor: _color(document, 'text_color'),
      mutedTextColor: _color(document, 'muted_text_color'),
      accentColor: _color(document, 'accent_color'),
      accentSoftColor: _color(document, 'accent_soft_color'),
      borderColor: _color(document, 'border_color'),
      diffColor: _color(document, 'diff_color'),
      quoteColor: _color(document, 'quote_color'),
      displayTextSize: _positive(document, 'display_text_size'),
      titleTextSize: _positive(document, 'title_text_size'),
      bodyTextSize: _positive(document, 'body_text_size'),
      metaTextSize: _positive(document, 'meta_text_size'),
      titleWeight: _fontWeight(document, 'title_weight'),
      bodyLineHeight: _positive(document, 'body_line_height'),
      labelLetterSpacing: _positive(document, 'label_letter_spacing'),
      iconSize: _positive(document, 'icon_size'),
      spacingUnit: _positive(document, 'spacing_unit'),
      cardRadius: _positive(document, 'card_radius'),
      pageMaxWidth: _positive(document, 'page_max_width'),
      formMaxWidth: _positive(document, 'form_max_width'),
      bodyTextScale: _positive(document, 'body_text_scale'),
      focusWidth: _positive(document, 'focus_width'),
      reducedMotion: Duration(
        milliseconds: _nonNegativeInteger(document, 'reduced_motion_ms'),
      ),
    );
  }

  static String _string(YamlMap document, String key) {
    final value = document[key];
    if (value is! String || value.isEmpty) {
      throw ConfigurationException(key, 'must be a non-empty string');
    }
    return value;
  }

  static Color _color(YamlMap document, String key) {
    final value = _string(document, key);
    final resources = SeparatorResources.current;
    final parsed = int.tryParse(
      value.replaceFirst(
        resources.text(SeparatorKeys.themeColorPrefix),
        resources.text(SeparatorKeys.themeHexPrefix),
      ),
    );
    if (parsed == null) {
      throw ConfigurationException(key, 'must be an ARGB hex colour');
    }
    return Color(parsed);
  }

  static double _positive(YamlMap document, String key) {
    final value = document[key];
    if (value is! num || value <= 0) {
      throw ConfigurationException(key, 'must be a positive number');
    }
    return value.toDouble();
  }

  static int _nonNegativeInteger(YamlMap document, String key) {
    final value = document[key];
    if (value is! int || value < 0) {
      throw ConfigurationException(key, 'must be a non-negative integer');
    }
    return value;
  }

  static FontWeight _fontWeight(YamlMap document, String key) {
    final value = document[key];
    if (value is! int || value % 100 != 0) {
      throw ConfigurationException(key, 'must be a font weight in hundreds');
    }
    final index = value ~/ 100 - 1;
    if (index < 0 || index >= FontWeight.values.length) {
      throw ConfigurationException(key, 'must name a font weight');
    }
    return FontWeight.values[index];
  }

  /// Declared name of the visual style.
  final String styleName;

  /// Font family used for patch payloads.
  final String monospaceFont;

  /// Colour of primary surfaces and of the topic feed.
  final Color surfaceColor;

  /// Colour of the sidebar and of secondary chrome.
  final Color surfaceAltColor;

  /// Colour of cards, bubbles and raised rows.
  final Color raisedSurfaceColor;

  /// Colour of the row that is currently selected.
  final Color selectedSurfaceColor;

  /// Primary reading colour.
  final Color textColor;

  /// Colour of secondary labels and metadata.
  final Color mutedTextColor;

  /// Accent reserved for unread and activity state.
  final Color accentColor;

  /// Muted accent used for chips and accent surfaces.
  final Color accentSoftColor;

  /// Colour of separators and outlines.
  final Color borderColor;

  /// Colour used for patch text.
  final Color diffColor;

  /// Colour used for quoted context text.
  final Color quoteColor;

  /// Size of pane and page headings.
  final double displayTextSize;

  /// Size of subject lines and author names.
  final double titleTextSize;

  /// Size of reading text.
  final double bodyTextSize;

  /// Size of counts, addresses and other metadata.
  final double metaTextSize;

  /// Weight applied to subject lines and author names.
  final FontWeight titleWeight;

  /// Line height applied to reading text.
  final double bodyLineHeight;

  /// Letter spacing applied to section labels.
  final double labelLetterSpacing;

  /// Size of the icons used by navigation and actions.
  final double iconSize;

  /// Base unit for all spacing.
  final double spacingUnit;

  /// Radius used by cards, bubbles and panes.
  final double cardRadius;

  /// Maximum width of a settings, list or plugin page.
  final double pageMaxWidth;

  /// Maximum width of a single setup form.
  final double formMaxWidth;

  /// Scale applied to reading text.
  final double bodyTextScale;

  /// Width of the keyboard focus outline.
  final double focusWidth;

  /// Duration used when the system requests reduced motion.
  final Duration reducedMotion;
}
