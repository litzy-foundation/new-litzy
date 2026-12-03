/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';

import 'app.dart';

/// Starts the Flutter client with a real in-process engine.
Future<void> main() async {
  late final AppBundle bundle;
  late final LmlpEngine engine;
  var engineStarted = false;
  final environment = Platform.environment;
  final reporter = AcceptanceReporter(
    environment[AppEnvironmentKeys.acceptance] == AppEnvironmentKeys.enabled,
  );
  WidgetsFlutterBinding.ensureInitialized();
  final deadline = await AppAcceptanceLimits.load();
  final phases = AcceptancePhaseTracker(reporter, deadline);
  try {
    final startup = await phases.run(
      AppAcceptancePhases.startupResources,
      AppStartupResources.load,
    );
    bundle = await phases.run(AppAcceptancePhases.assetBundle, AppBundle.load);
    final profilePath =
        environment[AppEnvironmentKeys.profilePath] ??
        await resolveProfilePath(bundle.profile.databasePath);
    final started = await phases.run(
      AppAcceptancePhases.engineStart,
      () => EngineClient.start(
        sqlResources: startup.sqlResources,
        separatorSource: startup.separatorSource,
        transferSource: startup.transferSource,
        pluginSchemaSource: startup.pluginSchemaSource,
        pluginCatalogueSource: startup.pluginCatalogueSource,
      ),
    );
    engine = started;
    engineStarted = true;
    final opened = await phases.run(
      AppAcceptancePhases.profileOpen,
      () => started.send(
        OpenProfileRequest(AppRequestKeys.openProfile, profilePath),
      ),
    );
    if (opened is ErrorResponse) throw ReadingFailure(opened.code);
    if (opened is! AckResponse) {
      throw ReadingFailure(AppRequestKeys.unexpectedResponse);
    }
    final transfer = EngineTransferSource(
      started,
      File(profilePath).parent.path,
    );
    final acceptanceTrigger = _acceptanceTrigger(environment);
    if (acceptanceTrigger != null) {
      reporter.reportTransfer(
        await phases.run(
          AppAcceptancePhases.transfer,
          () => transfer.run(acceptanceTrigger),
        ),
      );
    }
    if (environment[AppEnvironmentKeys.settings] ==
        AppEnvironmentKeys.enabled) {
      final settings = SettingsController(
        accounts: EngineAccountSource(started),
        sources: EngineSourceSource(started),
        messages: bundle.messages,
      );
      await phases.run(AppAcceptancePhases.settings, () async {
        await settings.refresh(
          channelCount: (await EngineReadingSource(started).channels()).length,
        );
      });
      reporter.reportSettings(
        settings.state.value,
        bundle.theme.styleName,
        SyncStage.idle,
      );
      settings.dispose();
    }
    if (environment[AppEnvironmentKeys.plugins] == AppEnvironmentKeys.enabled) {
      final governance = PluginGovernanceController(
        EnginePluginGovernanceSource(started),
        bundle.messages,
      );
      await phases.run(AppAcceptancePhases.plugins, governance.load);
      reporter.reportPluginGovernance(governance.state.value);
      governance.dispose();
    }
    const vault = CredentialVault(
      store: FlutterSecureStorageStore(),
      providers: [],
    );
    final oauthFactory = OAuthFrontendSessionFactory(
      engine: started,
      store: vault.store,
      registrationFactory: const OAuthRegistrationRequestFactory(),
      browser: _oauthBrowser(environment),
      onStatus: reporter.reportOAuthStatus,
    );
    final acceptanceEmail = environment[AppEnvironmentKeys.oauthEmail];
    if (reporter.enabled &&
        acceptanceEmail != null &&
        acceptanceEmail.isNotEmpty) {
      final setup = SetupController(
        source: EngineAccountSource(started),
        vault: vault,
        messages: bundle.messages,
        oauthStarter: oauthFactory,
      );
      await setup.submit(acceptanceEmail, '');
      setup.dispose();
    }
    runApp(
      LitzyApp(
        engine: engine,
        source: EngineReadingSource(engine),
        accountSource: EngineAccountSource(engine),
        sourceSource: EngineSourceSource(engine),
        transferSource: transfer,
        pluginGovernanceSource: EnginePluginGovernanceSource(engine),
        vault: vault,
        oauthStarter: oauthFactory,
        bundle: bundle,
        onLoaded: reporter.report,
        onSetupRequired: reporter.reportSetupRequired,
      ),
    );
  } on Object catch (error) {
    reporter.reportFailure(error);
    if (engineStarted) {
      await phases.run(AppAcceptancePhases.teardown, engine.close);
    }
    throw mapReadingFailure(error);
  }
}

OAuthBrowserLauncher _oauthBrowser(Map<String, String> environment) =>
    environment[OAuthEnvironmentKeys.acceptanceBrowser] ==
        OAuthEnvironmentKeys.loopbackBrowser
    ? const LoopbackOAuthFixtureBrowserLauncher()
    : const ProcessOAuthBrowserLauncher();

TransferTrigger? _acceptanceTrigger(Map<String, String> environment) {
  return switch (environment[AppEnvironmentKeys.transferTrigger]) {
    AppEnvironmentKeys.transferFolder => TransferTrigger.folder,
    AppEnvironmentKeys.transferSync => TransferTrigger.sync,
    _ => null,
  };
}
