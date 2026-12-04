/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';
import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_test_helpers.dart';

void main() {
  test('the Quiet Workshop tokens load from a versioned document', () {
    final theme = ThemeConfig.fromYaml('''
version: 1
style_name: Quiet Workshop
monospace_font: monospace
surface_color: "#FFFBFBF7"
surface_alt_color: "#FFF1F2EC"
raised_surface_color: "#FFFFFFFF"
selected_surface_color: "#FFE3EDE4"
text_color: "#FF191C1B"
muted_text_color: "#FF6C7370"
accent_color: "#FF2E6B3E"
accent_soft_color: "#FFD8E8DC"
border_color: "#FFDCE0D8"
diff_color: "#FF1B5E20"
quote_color: "#FF5B6C71"
display_text_size: 20.0
title_text_size: 15.0
body_text_size: 14.0
meta_text_size: 12.0
title_weight: 600
body_line_height: 1.45
label_letter_spacing: 1.2
icon_size: 18.0
spacing_unit: 8.0
card_radius: 10.0
page_max_width: 760.0
form_max_width: 520.0
body_text_scale: 1.0
focus_width: 2.0
reduced_motion_ms: 0
''');
    expect(theme.styleName, 'Quiet Workshop');
    expect(theme.accentColor.toARGB32(), 0xFF2E6B3E);
    expect(theme.selectedSurfaceColor.toARGB32(), 0xFFE3EDE4);
    expect(theme.titleWeight, FontWeight.w600);
    expect(theme.titleTextSize, 15.0);
    expect(theme.spacingUnit, 8.0);
    expect(theme.pageMaxWidth, 760.0);
    expect(theme.formMaxWidth, 520.0);
    expect(theme.focusWidth, 2.0);
    expect(theme.reducedMotion, Duration.zero);
  });

  test('a font weight that names no value is rejected', () {
    final source = resourceText('data/ui/theme.yaml')
        .replaceFirst('title_weight: 600', 'title_weight: 613');
    expect(
      () => ThemeConfig.fromYaml(source),
      throwsA(isA<ConfigurationException>()),
    );
  });

  test('an unsupported token version is rejected', () {
    expect(
      () => ThemeConfig.fromYaml(
        'version: 2${TextTokens.lineFeed}style_name: Other${TextTokens.lineFeed}',
      ),
      throwsA(isA<ConfigurationException>()),
    );
  });
}
