/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Named text values shared by deterministic domain algorithms.
///
/// Control characters and common markers are named here, while their values
/// live in the versioned separator resource, as required by R52, R57 and
/// ADR-0028.
library;

import 'format/separator_keys.dart';
import 'format/separator_resources.dart';

/// Named values used when analysing or constructing message text.
final class TextTokens {
  const TextTokens._();

  /// Line feed character.
  static String get lineFeed => String.fromCharCode(
    SeparatorResources.current.integer(SeparatorKeys.controlLineFeedCodeUnit),
  );

  /// Carriage return character.
  static String get carriageReturn => String.fromCharCode(
    SeparatorResources.current.integer(
      SeparatorKeys.controlCarriageReturnCodeUnit,
    ),
  );

  /// Horizontal tab character.
  static String get horizontalTab => String.fromCharCode(
    SeparatorResources.current.integer(
      SeparatorKeys.controlHorizontalTabCodeUnit,
    ),
  );

  /// Null character.
  static String get nullCharacter => String.fromCharCode(
    SeparatorResources.current.integer(SeparatorKeys.controlNullCodeUnit),
  );

  /// Unit separator used between fields of a SASL XOAUTH2 response.
  static String get unitSeparator => String.fromCharCode(
    SeparatorResources.current.integer(
      SeparatorKeys.controlUnitSeparatorCodeUnit,
    ),
  );

  /// Line ending used by the IMAP and NNTP wire protocols.
  static String get protocolLineEnding => carriageReturn + lineFeed;

  /// Lowest C0 control code unit.
  static const int firstControlCodeUnit = 0;

  /// Highest C0 control code unit.
  static const int lastControlCodeUnit = 31;

  /// Delete code unit, which is treated as a control character.
  static const int deleteCodeUnit = 127;

  /// Reports whether [value] contains a control character.
  ///
  /// A caller validates untrusted text with this function instead of building
  /// a regular expression from raw escapes, as required by R52.
  static bool containsControlCharacter(String value) {
    for (final unit in value.codeUnits) {
      if ((unit >= firstControlCodeUnit && unit <= lastControlCodeUnit) ||
          unit == deleteCodeUnit) {
        return true;
      }
    }
    return false;
  }

  /// Ordinary space.
  static String get space =>
      SeparatorResources.current.text(SeparatorKeys.textSpace);

  /// Citation marker used by email clients.
  static String get quoteMarker =>
      SeparatorResources.current.text(SeparatorKeys.textQuoteMarker);

  /// Opening angle bracket of a message identifier.
  static String get angleOpen =>
      SeparatorResources.current.text(SeparatorKeys.textAngleOpen);

  /// Closing angle bracket of a message identifier.
  static String get angleClose =>
      SeparatorResources.current.text(SeparatorKeys.textAngleClose);

  /// At sign used in message identifiers and addresses.
  static String get atSign =>
      SeparatorResources.current.text(SeparatorKeys.textAtSign);

  /// Colon used in header and marker prefixes.
  static String get colon =>
      SeparatorResources.current.text(SeparatorKeys.textColon);

  /// Hyphen used in diff headers.
  static String get hyphen =>
      SeparatorResources.current.text(SeparatorKeys.textHyphen);

  /// Plus sign used in diff headers.
  static String get plus =>
      SeparatorResources.current.text(SeparatorKeys.textPlus);

  /// Comma used in diff hunk ranges.
  static String get comma =>
      SeparatorResources.current.text(SeparatorKeys.textComma);

  /// Prefix of a synthetic identifier for a missing message.
  static String get missingPrefix =>
      SeparatorResources.current.text(SeparatorKeys.textMissingPrefix);

  /// Identifier of a synthetic grouping container.
  static String get groupIdentifier =>
      SeparatorResources.current.text(SeparatorKeys.textGroupIdentifier);

  /// Host used by synthetic identifiers.
  static String get localhost =>
      SeparatorResources.current.text(SeparatorKeys.textLocalhost);
}
