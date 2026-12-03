/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';

import 'account_source.dart';
import 'app_bundle.dart';
import 'plugin_governance_controller.dart';
import 'plugin_governance_screen.dart';
import 'plugin_governance_source.dart';
import 'reading_controller.dart';
import 'reading_source.dart';
import 'reading_shell.dart';
import 'reading_state.dart';
import 'settings_controller.dart';
import 'settings_screen.dart';
import 'setup_controller.dart';
import 'setup_screen.dart';
import 'source_list_controller.dart';
import 'source_source.dart';
import 'sources_screen.dart';
import 'sync_status_controller.dart';
import 'transfer_controller.dart';
import 'transfer_source.dart';
import 'transfer_screen.dart';

/// Root widget of the read-only Litzy client.
final class LitzyApp extends StatefulWidget {
  /// Creates the client over a local [engine] and a [source] that reads it.
  const LitzyApp({
    super.key,
    required this.engine,
    required this.source,
    required this.bundle,
    this.accountSource,
    this.vault,
    this.oauthStarter,
    this.onOAuthStatus,
    this.sourceSource,
    this.transferSource,
    this.pluginGovernanceSource,
    this.onLoaded,
    this.onSetupRequired,
  });

  /// Engine whose isolate is released when the application closes.
  final LmlpEngine engine;

  /// Typed reading source used by the controller.
  final ReadingSource source;

  /// Declarative resources loaded before the application starts.
  final AppBundle bundle;

  /// Typed account port used to show setup when no account is stored.
  final AccountSource? accountSource;

  /// Keychain vault used by the setup surface.
  final CredentialVault? vault;

  /// Shared OAuth session used when discovery reports bearer access.
  final OAuthFrontendStarter? oauthStarter;

  /// Optional observer of the final non-secret OAuth status.
  final void Function(OAuthFrontendStatus status)? onOAuthStatus;

  /// Typed list port used to add and remove user-owned mailing lists.
  final SourceSource? sourceSource;

  /// Typed port used to start declarative local transfer passes.
  final TransferSource? transferSource;

  /// Typed port that reads the governed plugin surface.
  final PluginGovernanceSource? pluginGovernanceSource;

  /// Optional observer called with the state after the first load.
  final void Function(ReadingState state)? onLoaded;

  /// Optional observer called when the setup gate opens.
  final VoidCallback? onSetupRequired;

  @override
  State<LitzyApp> createState() => _LitzyAppState();
}

final class _LitzyAppState extends State<LitzyApp> {
  late final ReadingController _controller;
  SetupController? _setup;
  bool _showSetup = false;

  @override
  void initState() {
    super.initState();
    _controller = ReadingController(widget.source, widget.bundle.messages);
    unawaited(
      _controller.load().then((_) {
        if (mounted) widget.onLoaded?.call(_controller.state);
      }),
    );
    if (widget.accountSource != null && widget.vault != null) {
      _setup = SetupController(
        source: widget.accountSource!,
        vault: widget.vault!,
        messages: widget.bundle.messages,
        oauthStarter: widget.oauthStarter,
        onOAuthStatus: widget.onOAuthStatus,
      );
      unawaited(
        widget.accountSource!
            .accounts()
            .then((accounts) {
              if (mounted && accounts.isEmpty) {
                setState(() => _showSetup = true);
                widget.onSetupRequired?.call();
              }
            })
            .catchError((Object _) {}),
      );
    }
  }

  @override
  void dispose() {
    _setup?.dispose();
    _controller.dispose();
    widget.engine.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.bundle.theme;
    return MaterialApp(
      title: widget.bundle.messages.appTitle,
      theme: ThemeData(
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
        colorScheme: ColorScheme.fromSeed(seedColor: theme.accentColor)
            .copyWith(
              surface: theme.surfaceColor,
              onSurface: theme.textColor,
              outline: theme.borderColor,
            ),
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(theme.cardRadius),
          ),
        ),
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(theme.bodyTextScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: _showSetup && _setup != null
          ? SetupScreen(
              controller: _setup!,
              theme: widget.bundle.theme,
              onSkip: () => setState(() => _showSetup = false),
            )
          : ReadingShell(
              controller: _controller,
              bundle: widget.bundle,
              onManageSources: widget.sourceSource == null
                  ? null
                  : _openSources,
              onManageTransfers: widget.transferSource == null
                  ? null
                  : _openTransfers,
              onManagePlugins: widget.pluginGovernanceSource == null
                  ? null
                  : _openPlugins,
              onManageSettings: _openSettings,
            ),
    );
  }

  void _openSources(BuildContext context) {
    final source = widget.sourceSource;
    if (source == null) return;
    final controller = SourceListController(source, widget.bundle.messages);
    unawaited(
      Navigator.of(context)
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => SourcesScreen(
                controller: controller,
                theme: widget.bundle.theme,
              ),
            ),
          )
          .whenComplete(controller.dispose),
    );
  }

  void _openTransfers(BuildContext context) {
    final source = widget.transferSource;
    if (source == null) return;
    final controller = TransferController(source, widget.bundle.messages);
    unawaited(
      Navigator.of(context)
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => TransferScreen(
                controller: controller,
                theme: widget.bundle.theme,
              ),
            ),
          )
          .whenComplete(controller.dispose),
    );
  }

  void _openPlugins(BuildContext context) {
    final source = widget.pluginGovernanceSource;
    if (source == null) return;
    final controller = PluginGovernanceController(
      source,
      widget.bundle.messages,
    );
    unawaited(
      Navigator.of(context)
          .push<void>(
            MaterialPageRoute<void>(
              builder: (_) => PluginGovernanceScreen(
                controller: controller,
                theme: widget.bundle.theme,
              ),
            ),
          )
          .whenComplete(controller.dispose),
    );
  }

  void _openSettings(BuildContext context) {
    final settings = SettingsController(
      accounts: widget.accountSource,
      sources: widget.sourceSource,
      messages: widget.bundle.messages,
    );
    final transfer = widget.transferSource;
    final sync = transfer == null
        ? null
        : SyncStatusController(transfer, widget.bundle.messages);
    unawaited(
      settings
          .refresh(channelCount: _controller.state.channels.length)
          .then(
            (_) => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(
                  controller: settings,
                  theme: widget.bundle.theme,
                  sync: sync,
                ),
              ),
            ),
          )
          .whenComplete(() {
            settings.dispose();
            sync?.dispose();
          }),
    );
  }
}
