/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:protocol/protocol.dart';

import 'app_request_keys.dart';
import 'reading_failure.dart';

/// Converts an exception at the client boundary into a deterministic failure.
ReadingFailure mapReadingFailure(Object error) => switch (error) {
  ReadingFailure() => error,
  LmlpTimeoutException() => ReadingFailure(AppRequestKeys.transportTimeout),
  StateError() => ReadingFailure(AppRequestKeys.transportClosed),
  _ => ReadingFailure(AppRequestKeys.unexpectedFailure),
};
