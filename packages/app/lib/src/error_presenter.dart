/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:l10n/l10n.dart';

import 'app_request_keys.dart';
import 'reading_failure.dart';

/// Selects the localized sentence for a deterministic reading failure.
final class ErrorPresenter {
  /// Creates a presenter over [messages].
  const ErrorPresenter(this._messages);

  final AppMessages _messages;

  /// Returns the sentence to show for [failure].
  String present(ReadingFailure failure) {
    final code = failure.code;
    if (code == AppRequestKeys.profileNotOpen) {
      return _messages.errorProfileNotOpen;
    }
    if (code == AppRequestKeys.profileOpenFailed) {
      return _messages.errorProfileOpenFailed;
    }
    if (code == AppRequestKeys.channelListFailed) {
      return _messages.errorChannelListFailed;
    }
    if (code == AppRequestKeys.threadListFailed) {
      return _messages.errorThreadListFailed;
    }
    if (code == AppRequestKeys.threadFailed) {
      return _messages.errorThreadFailed;
    }
    if (code == AppRequestKeys.transportTimeout) {
      return _messages.errorTransportTimeout;
    }
    if (code == AppRequestKeys.transportClosed) {
      return _messages.errorTransportClosed;
    }
    if (code == AppRequestKeys.unexpectedFailure) {
      return _messages.errorUnexpectedFailure;
    }
    return _messages.errorUnknown;
  }
}
