/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// The embedded engine and the client that starts it on a separate isolate.
///
/// R14 requires the engine to live inside the client process, and ADR-0003
/// requires every exchange with it to use typed LMLP messages.
library;

export 'src/access/access_policy.dart';
export 'src/access/access_policy_environment_keys.dart';
export 'src/access/access_policy_file.dart';
export 'src/access/account_discovery_service.dart';
export 'src/access/account_login_verifier.dart';
export 'src/access/account_setup_service.dart';
export 'src/access/discovery_exception.dart';
export 'src/access/discovery_http_client.dart';
export 'src/access/dns_srv_resolver.dart';
export 'src/access/http_discovery_client.dart';
export 'src/access/imap_login_verifier.dart';
export 'src/access/oauth_discovery_exception.dart';
export 'src/access/oauth_metadata_discovery_service.dart';
export 'src/access/oauth_registration_exception.dart';
export 'src/access/oauth_registration_http_client.dart';
export 'src/access/oauth_registration_request_factory.dart';
export 'src/access/oauth_registration_service.dart';
export 'src/access/setup_exception.dart';
export 'src/access/udp_dns_srv_resolver.dart';
export 'src/engine_client.dart';
export 'src/engine_isolate.dart';
export 'src/ingestion/audit_service.dart';
export 'src/ingestion/catalog.dart';
export 'src/ingestion/channel_mapper.dart';
export 'src/ingestion/draft_service.dart';
export 'src/ingestion/export_exception.dart';
export 'src/ingestion/export_service.dart';
export 'src/ingestion/imap_client.dart';
export 'src/ingestion/list_message_ingestor.dart';
export 'src/ingestion/local_import_service.dart';
export 'src/ingestion/local_mail_parser.dart';
export 'src/ingestion/mailbox_action.dart';
export 'src/ingestion/mailbox_port.dart';
export 'src/ingestion/message_headers.dart';
export 'src/ingestion/mode_b_sync_service.dart';
export 'src/ingestion/mode_c_sync_service.dart';
export 'src/ingestion/nntp_client.dart';
export 'src/ingestion/public_inbox_client.dart';
export 'src/ingestion/purge_coordinator.dart';
export 'src/storage/account_record.dart';
export 'src/storage/blob_store.dart';
export 'src/storage/channel_record.dart';
export 'src/storage/legacy_blob_migrator.dart';
export 'src/storage/local_blob_store.dart';
export 'src/storage/local_database.dart';
export 'src/storage/message_record.dart';
export 'src/storage/schema_file.dart';
export 'src/storage/sql_keys.dart';
export 'src/storage/sql_resource_installer.dart';
export 'src/storage/sql_resource_set.dart';
export 'src/storage/sql_resources.dart';
export 'src/storage/sqlite_settings.dart';
export 'src/transfer/transfer_catalogue.dart';
export 'src/transfer/transfer_exception.dart';
export 'src/transfer/transfer_format.dart';
export 'src/transfer/transfer_result.dart';
export 'src/transfer/transfer_rule.dart';
export 'src/transfer/transfer_rule_exception.dart';
export 'src/transfer/transfer_rule_set.dart';
export 'src/transfer/transfer_service.dart';
export 'src/transfer/transfer_trigger.dart';
export 'src/storage/sync_cursor.dart';
