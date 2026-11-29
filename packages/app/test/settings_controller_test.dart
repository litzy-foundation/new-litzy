/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

import 'app_test_helpers.dart';
import 'fake_account_source.dart';
import 'fake_source_source.dart';

void main() {
  initializeAppTests();

  final messages = AppMessages(
    FluentCatalog.parse(resourceText('data/l10n/en.ftl')),
  );

  test('settings publishes non-secret counts from the typed ports', () async {
    final controller = SettingsController(
      accounts: FakeAccountSource(
        stored: const [
          (
            id: 'one',
            email: 'user@example.com',
            imapHost: 'mail.example.com',
            imapPort: 993,
            smtpHost: 'mail.example.com',
            smtpPort: 465,
            authentication: 'password',
            listId: 'example.com',
            createdAt: 1,
          ),
        ],
      ),
      sources: FakeSourceSource(),
      messages: messages,
    );
    addTearDown(controller.dispose);

    await controller.refresh(channelCount: 2);

    expect(controller.state.value.accountCount, 1);
    expect(controller.state.value.listCount, 0);
    expect(controller.state.value.channelCount, 2);
    expect(controller.state.value.message, isEmpty);
  });

  test('a failing port produces a localized error and zero counts', () async {
    final sources = FakeSourceSource()..fail = true;
    final controller = SettingsController(sources: sources, messages: messages);
    addTearDown(controller.dispose);

    await controller.refresh();

    expect(controller.state.value.listCount, 0);
    expect(controller.state.value.message, messages.settingsError);
  });

  test('absent ports report zero without an error', () async {
    final controller = SettingsController(messages: messages);
    addTearDown(controller.dispose);

    await controller.refresh();

    expect(controller.state.value.accountCount, 0);
    expect(controller.state.value.message, isEmpty);
  });
}
