/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:isolate';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'plugins/plugin_resources.dart';
import 'request_handler.dart';
import 'storage/sql_resource_installer.dart';
import 'storage/sql_resource_set.dart';
import 'transfer/transfer_catalogue.dart';

/// Entry point of the engine isolate.
///
/// It announces its receive port through an [EngineReadyEvent], then answers
/// typed requests until a shutdown request arrives.
void engineIsolateEntry(
  ({
    SendPort uiPort,
    SqlResourceSet? sqlResources,
    String? separatorSource,
    String? transferSource,
    String? pluginSchemaSource,
    String? pluginCatalogueSource,
  })
  message,
) {
  final uiPort = message.uiPort;
  final sqlResources = message.sqlResources;
  final separatorSource = message.separatorSource;
  final transferSource = message.transferSource;
  final pluginSchemaSource = message.pluginSchemaSource;
  final pluginCatalogueSource = message.pluginCatalogueSource;
  if (separatorSource != null) {
    SeparatorResources.install(SeparatorResources.fromYaml(separatorSource));
  }
  if (sqlResources != null) SqlResourceInstaller.install(sqlResources);
  if (transferSource != null) TransferCatalogue.install(transferSource);
  if (pluginSchemaSource != null && pluginCatalogueSource != null) {
    PluginResources.install(
      schema: pluginSchemaSource,
      catalogue: pluginCatalogueSource,
    );
  }
  final receivePort = ReceivePort();
  uiPort.send(EngineReadyEvent(port: receivePort.sendPort));
  final transport = InProcessLmlpTransport(
    sendPort: uiPort,
    receivePort: receivePort,
  );
  final handler = EngineRequestHandler();
  transport.requests.listen((request) async {
    final response = await handler.handle(request);
    transport.send(response);
    if (request is ShutdownRequest) {
      transport.close();
    }
  });
}
