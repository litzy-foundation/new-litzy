/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'app_asset_keys.dart';
import 'configuration_exception.dart';

/// Declarative measurements used by the adaptive reading layout.
///
/// R91 keeps every geometry of the redesign in this file, so a pane, a row or
/// a bubble is sized from a key instead of a literal in a widget.
final class LayoutConfig {
  /// Creates a layout configuration with the given [values].
  const LayoutConfig({
    required this.desktopMinWidth,
    required this.channelPaneWidth,
    required this.threadPaneWidth,
    required this.threadIndent,
    required this.branchGuideWidth,
    required this.cardPadding,
    required this.headerHeight,
    required this.topicRowMinHeight,
    required this.avatarSize,
    required this.bubbleMaxWidth,
    required this.composerHeight,
    required this.dividerWidth,
  });

  /// Reads layout values from [bundle], or from the root asset bundle.
  static Future<LayoutConfig> load([AssetBundle? bundle]) async {
    final selected = bundle ?? rootBundle;
    final source = await selected.loadString(AppAssetKeys.layout);
    return LayoutConfig.fromYaml(source);
  }

  /// Parses a versioned layout document.
  factory LayoutConfig.fromYaml(String source) {
    final document = loadYaml(source);
    if (document is! YamlMap || document['version'] != 1) {
      throw const ConfigurationException('version', 'is not supported');
    }
    return LayoutConfig(
      desktopMinWidth: _integer(document, 'desktop_min_width'),
      channelPaneWidth: _integer(document, 'channel_pane_width'),
      threadPaneWidth: _integer(document, 'thread_pane_width'),
      threadIndent: _integer(document, 'thread_indent'),
      branchGuideWidth: _integer(document, 'branch_guide_width'),
      cardPadding: _integer(document, 'card_padding'),
      headerHeight: _integer(document, 'header_height'),
      topicRowMinHeight: _integer(document, 'topic_row_min_height'),
      avatarSize: _integer(document, 'avatar_size'),
      bubbleMaxWidth: _integer(document, 'bubble_max_width'),
      composerHeight: _integer(document, 'composer_height'),
      dividerWidth: _integer(document, 'divider_width'),
    );
  }

  static int _integer(YamlMap document, String key) {
    final value = document[key];
    if (value is! int) {
      throw ConfigurationException(key, 'must be an integer');
    }
    return value;
  }

  /// Width at which the desktop layout replaces the mobile stack.
  final int desktopMinWidth;

  /// Width of the channel pane in the desktop layout.
  final int channelPaneWidth;

  /// Width of the conversation pane in the desktop layout.
  final int threadPaneWidth;

  /// Horizontal space added for each reply branch.
  final int threadIndent;

  /// Width of the vertical guide that connects a reply to its parent.
  final int branchGuideWidth;

  /// Padding around one message card.
  final int cardPadding;

  /// Height of the pane and application headers.
  final int headerHeight;

  /// Minimum height of one topic row in the feed.
  final int topicRowMinHeight;

  /// Diameter of the author initial shown beside a message.
  final int avatarSize;

  /// Maximum width of one message bubble.
  final int bubbleMaxWidth;

  /// Height of the composer preview bar.
  final int composerHeight;

  /// Thickness of the dividers between panes.
  final int dividerWidth;
}
