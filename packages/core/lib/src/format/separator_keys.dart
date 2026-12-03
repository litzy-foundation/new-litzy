/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Named keys of the declarative separator and marker resource.
///
/// Each key is a path of YAML sections and leaves. Source code passes a key to
/// [SeparatorResources], never the structural value itself, as required by R57
/// and ADR-0028.
library;

/// Keys identifying one value in `data/format/separators.yaml`.
final class SeparatorKeys {
  const SeparatorKeys._();

  /// Line feed code unit.
  static const List<String> controlLineFeedCodeUnit = <String>[
    'control',
    'line_feed_code_unit',
  ];

  /// Carriage return code unit.
  static const List<String> controlCarriageReturnCodeUnit = <String>[
    'control',
    'carriage_return_code_unit',
  ];

  /// Horizontal tab code unit.
  static const List<String> controlHorizontalTabCodeUnit = <String>[
    'control',
    'horizontal_tab_code_unit',
  ];

  /// Null code unit.
  static const List<String> controlNullCodeUnit = <String>[
    'control',
    'null_code_unit',
  ];

  /// Unit separator code unit used by the SASL XOAUTH2 response.
  static const List<String> controlUnitSeparatorCodeUnit = <String>[
    'control',
    'unit_separator_code_unit',
  ];

  /// Ordinary space.
  static const List<String> textSpace = <String>['text', 'space'];

  /// Citation marker used by email clients.
  static const List<String> textQuoteMarker = <String>['text', 'quote_marker'];

  /// Opening angle bracket of a message identifier.
  static const List<String> textAngleOpen = <String>['text', 'angle_open'];

  /// Closing angle bracket of a message identifier.
  static const List<String> textAngleClose = <String>['text', 'angle_close'];

  /// At sign used in addresses and identifiers.
  static const List<String> textAtSign = <String>['text', 'at_sign'];

  /// Colon used in header prefixes.
  static const List<String> textColon = <String>['text', 'colon'];

  /// Hyphen used in diff headers.
  static const List<String> textHyphen = <String>['text', 'hyphen'];

  /// Plus sign used in diff headers.
  static const List<String> textPlus = <String>['text', 'plus'];

  /// Comma used in diff ranges.
  static const List<String> textComma = <String>['text', 'comma'];

  /// Prefix of a synthetic identifier for a missing message.
  static const List<String> textMissingPrefix = <String>[
    'text',
    'missing_prefix',
  ];

  /// Identifier of a synthetic grouping container.
  static const List<String> textGroupIdentifier = <String>[
    'text',
    'group_identifier',
  ];

  /// Local host name used by loopback fixtures.
  static const List<String> textLocalhost = <String>['text', 'localhost'];

  /// IPv4 loopback address used by local fixtures.
  static const List<String> textLoopbackIpv4 = <String>[
    'text',
    'loopback_ipv4',
  ];

  /// IPv6 loopback address used by local fixtures.
  static const List<String> textLoopbackIpv6 = <String>[
    'text',
    'loopback_ipv6',
  ];

  /// Separator between segments of a thread traversal key.
  static const List<String> threadTraversalKeySeparator = <String>[
    'thread',
    'traversal_key_separator',
  ];

  /// Printf template for one segment of a thread traversal key.
  static const List<String> threadTraversalKeyTemplate = <String>[
    'thread',
    'traversal_key_template',
  ];

  /// Opening marker of a named template placeholder.
  static const List<String> formatTemplateOpen = <String>[
    'format',
    'template_open',
  ];

  /// Closing marker of a named template placeholder.
  static const List<String> formatTemplateClose = <String>[
    'format',
    'template_close',
  ];

  /// Separator between an acceptance key and its value.
  static const List<String> formatKeyValueSeparator = <String>[
    'format',
    'key_value_separator',
  ];

  /// Opening marker around a matched term in a search snippet.
  static const List<String> searchSnippetOpen = <String>[
    'search',
    'snippet_open',
  ];

  /// Closing marker around a matched term in a search snippet.
  static const List<String> searchSnippetClose = <String>[
    'search',
    'snippet_close',
  ];

  /// Marker that replaces omitted words in a search snippet.
  static const List<String> searchSnippetEllipsis = <String>[
    'search',
    'snippet_ellipsis',
  ];

  /// Maximum number of words included in a search snippet.
  static const List<String> searchSnippetMaxTokens = <String>[
    'search',
    'snippet_max_tokens',
  ];

  /// Location of the separator resource inside a checkout or asset bundle.
  static const List<String> resourceFile = <String>['resource', 'file'];

  /// Candidate parent prefixes used by workspace resource locators.
  static const List<String> resourceParents = <String>['resource', 'parents'];

  /// Name of the file that identifies the workspace root.
  static const List<String> resourceWorkspaceManifest = <String>[
    'resource',
    'workspace_manifest',
  ];

  /// Text that identifies the CLI package in the workspace manifest.
  static const List<String> resourceWorkspaceCliMarker = <String>[
    'resource',
    'workspace_cli_marker',
  ];

  /// Windows path separator used by tests that normalise paths.
  static const List<String> resourcePathWindowsSeparator = <String>[
    'resource',
    'path_windows_separator',
  ];

  /// POSIX path separator used by asset locations.
  static const List<String> resourcePathPosixSeparator = <String>[
    'resource',
    'path_posix_separator',
  ];

  /// Name of the versioned data directory at the workspace root.
  static const List<String> resourceDataDirectory = <String>[
    'resource',
    'data_directory',
  ];

  /// Separator used inside asset keys.
  static const List<String> resourceAssetPathSeparator = <String>[
    'resource',
    'asset_path_separator',
  ];

  /// Name of the workspace directory that holds all Dart packages.
  static const List<String> resourcePackageDirectoryName = <String>[
    'resource',
    'package_directory_name',
  ];

  /// Name of the engine package that owns the standalone SQL resources.
  static const List<String> resourceEnginePackageName = <String>[
    'resource',
    'engine_package_name',
  ];

  /// Directory inside the client package that holds generated bundle assets.
  static const List<String> resourceAppAssetDirectory = <String>[
    'resource',
    'app_asset_directory',
  ];

  /// Prefix of an ARGB colour literal.
  static const List<String> themeColorPrefix = <String>[
    'theme',
    'color_prefix',
  ];

  /// Prefix of a Dart hexadecimal literal.
  static const List<String> themeHexPrefix = <String>['theme', 'hex_prefix'];

  /// Prefix of a long command line option.
  static const List<String> cliOptionPrefix = <String>['cli', 'option_prefix'];

  /// Length of the long option prefix.
  static const List<String> cliOptionPrefixLength = <String>[
    'cli',
    'option_prefix_length',
  ];

  /// Location template of the English Fluent catalogue.
  static const List<String> cliMessagesPathTemplate = <String>[
    'cli',
    'messages_path_template',
  ];

  /// Name of the command that stores a user-owned list definition.
  static const List<String> cliAddSourceCommand = <String>[
    'cli',
    'add_source_command',
  ];

  /// Name of the command that removes a user-owned list definition.
  static const List<String> cliRemoveSourceCommand = <String>[
    'cli',
    'remove_source_command',
  ];

  /// Name of the command that exports verified local mail.
  static const List<String> cliExportCommand = <String>[
    'cli',
    'export_command',
  ];

  /// Name of the command that runs declarative transfer rules.
  static const List<String> cliTransferCommand = <String>[
    'cli',
    'transfer_command',
  ];

  /// Profile root option of a transfer command.
  static const List<String> cliTransferOptionRoot = <String>[
    'cli',
    'transfer_options',
    'root',
  ];

  /// Trigger option of a transfer command.
  static const List<String> cliTransferOptionTrigger = <String>[
    'cli',
    'transfer_options',
    'trigger',
  ];

  /// Root option of an export command.
  static const List<String> cliExportOptionRoot = <String>[
    'cli',
    'export_options',
    'root',
  ];

  /// Output option of an export command.
  static const List<String> cliExportOptionOutput = <String>[
    'cli',
    'export_options',
    'output',
  ];

  /// Name of the mbox mail format.
  static const List<String> cliMailFormatMbox = <String>[
    'cli',
    'mail_formats',
    'mbox',
  ];

  /// Name of the patch mail format.
  static const List<String> cliMailFormatPatch = <String>[
    'cli',
    'mail_formats',
    'patch',
  ];

  /// Value of a folder-triggered transfer rule.
  static const List<String> transferTriggerFolder = <String>[
    'transfer',
    'trigger_folder',
  ];

  /// Value of a sync-triggered transfer rule.
  static const List<String> transferTriggerSync = <String>[
    'transfer',
    'trigger_sync',
  ];

  /// Value of an mbox transfer format.
  static const List<String> transferImportMbox = <String>[
    'transfer',
    'import_mbox',
  ];

  /// Value of a Maildir transfer format.
  static const List<String> transferImportMaildir = <String>[
    'transfer',
    'import_maildir',
  ];

  /// Value of an mbox export format.
  static const List<String> transferExportMbox = <String>[
    'transfer',
    'export_mbox',
  ];

  /// Value of a patch export format.
  static const List<String> transferExportPatch = <String>[
    'transfer',
    'export_patch',
  ];

  /// Only action a declarative transfer rule may request.
  static const List<String> transferActionImport = <String>[
    'transfer',
    'action_import',
  ];

  /// Actions that a declarative transfer rule must never request.
  static const List<String> transferForbiddenActions = <String>[
    'transfer',
    'forbidden_actions',
  ];

  /// File extension of an exported mbox archive.
  static const List<String> transferExportExtensionMbox = <String>[
    'transfer',
    'export_extension_mbox',
  ];

  /// File extension of an exported patch.
  static const List<String> transferExportExtensionPatch = <String>[
    'transfer',
    'export_extension_patch',
  ];

  /// Template that names one exported file.
  static const List<String> transferExportFileNameTemplate = <String>[
    'transfer',
    'export_file_name_template',
  ];

  /// File name of the declarative transfer rule catalogue.
  static const List<String> transferResourceFileName = <String>[
    'transfer',
    'resource_file_name',
  ];

  /// Directory under `data` that holds the plugin governance resources.
  static const List<String> pluginDataDirectory = <String>[
    'plugins',
    'data_directory',
  ];

  /// File name of the declarative plugin governance schema.
  static const List<String> pluginSchemaFileName = <String>[
    'plugins',
    'schema_file_name',
  ];

  /// File name of the declarative plugin declaration catalogue.
  static const List<String> pluginCatalogueFileName = <String>[
    'plugins',
    'catalogue_file_name',
  ];

  /// Separator inside one transfer state key.
  static const List<String> transferStateKeySeparator = <String>[
    'transfer',
    'state_key_separator',
  ];

  /// Identifier option of an added list definition.
  static const List<String> cliSourceOptionId = <String>[
    'cli',
    'source_options',
    'id',
  ];

  /// Label option of an added list definition.
  static const List<String> cliSourceOptionLabel = <String>[
    'cli',
    'source_options',
    'label',
  ];

  /// List identifier option of an added list definition.
  static const List<String> cliSourceOptionListId = <String>[
    'cli',
    'source_options',
    'list_id',
  ];

  /// NNTP host option of an added list definition.
  static const List<String> cliSourceOptionNntpHost = <String>[
    'cli',
    'source_options',
    'nntp_host',
  ];

  /// NNTP port option of an added list definition.
  static const List<String> cliSourceOptionNntpPort = <String>[
    'cli',
    'source_options',
    'nntp_port',
  ];

  /// Newsgroup option of an added list definition.
  static const List<String> cliSourceOptionNewsgroup = <String>[
    'cli',
    'source_options',
    'newsgroup',
  ];

  /// Public-inbox option of an added list definition.
  static const List<String> cliSourceOptionInboxUrl = <String>[
    'cli',
    'source_options',
    'inbox_url',
  ];

  /// Default local blob folder of a profile.
  static const List<String> profileDefaultBlobsFolder = <String>[
    'profile',
    'default_blobs_folder',
  ];

  /// Extension of a compressed local message blob.
  static const List<String> profileBlobFileExtension = <String>[
    'profile',
    'blob_file_extension',
  ];

  /// Pattern matching runs of whitespace.
  static const List<String> regexWhitespace = <String>['regex', 'whitespace'];

  /// Pattern matching a DNS hostname.
  static const List<String> regexHostname = <String>['regex', 'hostname'];

  /// Pattern matching an unsigned integer.
  static const List<String> regexNumericUid = <String>['regex', 'numeric_uid'];

  /// Pattern matching characters stripped from a message identifier.
  static const List<String> regexMessageIdStrip = <String>[
    'regex',
    'message_id_strip',
  ];

  /// Pattern matching a message identifier.
  static const List<String> regexMessageId = <String>['regex', 'message_id'];

  /// Pattern matching a reply or forward subject prefix.
  static const List<String> regexThreadReplyPrefix = <String>[
    'regex',
    'thread_reply_prefix',
  ];

  /// Pattern matching a unified diff hunk header.
  static const List<String> regexDiffHunkHeader = <String>[
    'regex',
    'diff_hunk_header',
  ];

  /// Pattern matching unified diff metadata.
  static const List<String> regexDiffIndexLine = <String>[
    'regex',
    'diff_index_line',
  ];

  /// Pattern matching a unified diff file header.
  static const List<String> regexDiffFileHeader = <String>[
    'regex',
    'diff_file_header',
  ];

  /// Pattern matching the UID marker in an IMAP response.
  static const List<String> regexImapUid = <String>['regex', 'imap_uid'];

  /// Pattern matching the IMAP capability response.
  static const List<String> regexImapCapability = <String>[
    'regex',
    'imap_capability',
  ];

  /// Pattern matching square brackets in an IMAP response.
  static const List<String> regexImapBrackets = <String>[
    'regex',
    'imap_brackets',
  ];

  /// Pattern matching an IMAP literal length suffix.
  static const List<String> regexImapLiteralLength = <String>[
    'regex',
    'imap_literal_length',
  ];

  /// Pattern matching one Fluent entry.
  static const List<String> regexFluentEntry = <String>[
    'regex',
    'fluent_entry',
  ];

  /// Pattern matching one Fluent variable placeholder.
  static const List<String> regexFluentPlaceholder = <String>[
    'regex',
    'fluent_placeholder',
  ];

  /// Separator inside a URI path.
  static const List<String> uriPathSeparator = <String>[
    'uri',
    'path_separator',
  ];

  /// Separator between an authority and its port.
  static const List<String> uriAuthoritySeparator = <String>[
    'uri',
    'authority_separator',
  ];

  /// Marker for a parent path component.
  static const List<String> uriParentPathMarker = <String>[
    'uri',
    'parent_path_marker',
  ];

  /// Separator between DNS domain labels.
  static const List<String> uriDomainLabelSeparator = <String>[
    'uri',
    'domain_label_separator',
  ];

  /// Separator between mail headers and body.
  static const List<String> mailHeaderBodySeparator = <String>[
    'mail',
    'header_body_separator',
  ];

  /// Envelope marker of an mbox message.
  static const List<String> mailMboxFromPrefix = <String>[
    'mail',
    'mbox_from_prefix',
  ];

  /// Escaped envelope marker inside an mbox body.
  static const List<String> mailEscapedFromPrefix = <String>[
    'mail',
    'escaped_from_prefix',
  ];

  /// Current-message folder of a Maildir mailbox.
  static const List<String> mailMaildirCur = <String>['mail', 'maildir_cur'];

  /// New-message folder of a Maildir mailbox.
  static const List<String> mailMaildirNew = <String>['mail', 'maildir_new'];

  /// Prefix of a hidden file.
  static const List<String> mailHiddenFilePrefix = <String>[
    'mail',
    'hidden_file_prefix',
  ];

  /// Prefix of a reply subject.
  static const List<String> mailReplyPrefix = <String>['mail', 'reply_prefix'];

  /// Template of a generated reply subject.
  static const List<String> mailReplyTemplate = <String>[
    'mail',
    'reply_template',
  ];

  /// Template of a quoted reply attribution.
  static const List<String> mailAttributionTemplate = <String>[
    'mail',
    'attribution_template',
  ];

  /// Prefix of a local draft identifier.
  static const List<String> mailDraftIdPrefix = <String>[
    'mail',
    'draft_id_prefix',
  ];

  /// Default port used when the user omits the NNTP port.
  static const List<String> nntpDefaultPort = <String>['nntp', 'default_port'];

  /// Empty command used to read an NNTP greeting.
  static const List<String> nntpEmptyCommand = <String>[
    'nntp',
    'empty_command',
  ];

  /// NNTP group command template.
  static const List<String> nntpCommandGroup = <String>[
    'nntp',
    'command_group',
  ];

  /// NNTP overview command template.
  static const List<String> nntpCommandOverview = <String>[
    'nntp',
    'command_overview',
  ];

  /// NNTP article command template.
  static const List<String> nntpCommandArticle = <String>[
    'nntp',
    'command_article',
  ];

  /// Separator between NNTP headers and body.
  static const List<String> nntpHeaderBodySeparator = <String>[
    'nntp',
    'header_body_separator',
  ];

  /// Multiline terminator of an NNTP response.
  static const List<String> nntpTerminator = <String>['nntp', 'terminator'];

  /// Dot-stuffing prefix of an NNTP response.
  static const List<String> nntpDotStuffingPrefix = <String>[
    'nntp',
    'dot_stuffing_prefix',
  ];

  /// Template of an NNTP endpoint identifier.
  static const List<String> nntpEndpointTemplate = <String>[
    'nntp',
    'endpoint_template',
  ];

  /// OK greeting of an IMAP server.
  static const List<String> imapGreetingOk = <String>['imap', 'greeting_ok'];

  /// Pre-authenticated greeting of an IMAP server.
  static const List<String> imapGreetingPreauth = <String>[
    'imap',
    'greeting_preauth',
  ];

  /// Prefix of an untagged IMAP search response.
  static const List<String> imapSearchPrefix = <String>[
    'imap',
    'search_prefix',
  ];

  /// Prefix of every untagged IMAP response.
  static const List<String> imapUntaggedPrefix = <String>[
    'imap',
    'untagged_prefix',
  ];

  /// OK status marker of an IMAP response.
  static const List<String> imapStatusOk = <String>['imap', 'status_ok'];

  /// Prefix of an IMAP command tag.
  static const List<String> imapTagPrefix = <String>['imap', 'tag_prefix'];

  /// Separator after an IMAP command tag.
  static const List<String> imapCommandSeparator = <String>[
    'imap',
    'command_separator',
  ];

  /// Separator inside an IMAP UID list.
  static const List<String> imapUidListSeparator = <String>[
    'imap',
    'uid_list_separator',
  ];

  /// IMAP MOVE capability marker.
  static const List<String> imapCapabilityMove = <String>[
    'imap',
    'capability_move',
  ];

  /// IMAP UIDPLUS capability marker.
  static const List<String> imapCapabilityUidplus = <String>[
    'imap',
    'capability_uidplus',
  ];

  /// IMAP deleted flag marker.
  static const List<String> imapFlagDeleted = <String>['imap', 'flag_deleted'];

  /// IMAP seen flag marker.
  static const List<String> imapFlagSeen = <String>['imap', 'flag_seen'];

  /// IMAP capability command template.
  static const List<String> imapCommandCapability = <String>[
    'imap',
    'command_capability',
  ];

  /// IMAP login command verb.
  static const List<String> imapCommandLoginVerb = <String>[
    'imap',
    'command_login_verb',
  ];

  /// IMAP login command template.
  static const List<String> imapCommandLogin = <String>[
    'imap',
    'command_login',
  ];

  /// IMAP continuation marker that requests a SASL response.
  static const List<String> imapContinuationPrefix = <String>[
    'imap',
    'continuation_prefix',
  ];

  /// IMAP capability that declares OAuth bearer support.
  static const List<String> imapCapabilityXoauth2 = <String>[
    'imap',
    'capability_xoauth2',
  ];

  /// IMAP command that starts XOAUTH2 authentication.
  static const List<String> imapCommandAuthenticateXoauth2 = <String>[
    'imap',
    'command_authenticate_xoauth2',
  ];

  /// Field marker that introduces the username in XOAUTH2.
  static const List<String> imapXoauth2UserMarker = <String>[
    'imap',
    'xoauth2_user_marker',
  ];

  /// Field marker that introduces the bearer token in XOAUTH2.
  static const List<String> imapXoauth2BearerMarker = <String>[
    'imap',
    'xoauth2_bearer_marker',
  ];

  /// Failure code for an XOAUTH2 credential that is unsafe to send.
  static const List<String> imapErrorUnsafeCredential = <String>[
    'imap',
    'error_unsafe_credential',
  ];

  /// IMAP search command template.
  static const List<String> imapCommandUidSearchAll = <String>[
    'imap',
    'command_uid_search_all',
  ];

  /// IMAP fetch command template.
  static const List<String> imapCommandUidFetch = <String>[
    'imap',
    'command_uid_fetch',
  ];

  /// IMAP mailbox creation command template.
  static const List<String> imapCommandCreate = <String>[
    'imap',
    'command_create',
  ];

  /// IMAP move command template.
  static const List<String> imapCommandUidMove = <String>[
    'imap',
    'command_uid_move',
  ];

  /// IMAP copy command template.
  static const List<String> imapCommandUidCopy = <String>[
    'imap',
    'command_uid_copy',
  ];

  /// IMAP delete flag command template.
  static const List<String> imapCommandUidStoreDeleted = <String>[
    'imap',
    'command_uid_store_deleted',
  ];

  /// IMAP seen flag command template.
  static const List<String> imapCommandUidStoreSeen = <String>[
    'imap',
    'command_uid_store_seen',
  ];

  /// IMAP expunge command template.
  static const List<String> imapCommandUidExpunge = <String>[
    'imap',
    'command_uid_expunge',
  ];

  /// IMAP select command template.
  static const List<String> imapCommandSelect = <String>[
    'imap',
    'command_select',
  ];

  /// IMAP logout command template.
  static const List<String> imapCommandLogout = <String>[
    'imap',
    'command_logout',
  ];

  /// Wrapper of an IMAP quoted string.
  static const List<String> imapQuoteWrapper = <String>[
    'imap',
    'quote_wrapper',
  ];

  /// Source escape marker of an IMAP quoted string.
  static const List<String> imapQuoteEscapeSource = <String>[
    'imap',
    'quote_escape_source',
  ];

  /// Replacement escape marker of an IMAP quoted string.
  static const List<String> imapQuoteEscapeTarget = <String>[
    'imap',
    'quote_escape_target',
  ];

  /// Escaped wrapper of an IMAP quoted string.
  static const List<String> imapQuoteEscapedWrapper = <String>[
    'imap',
    'quote_escaped_wrapper',
  ];

  /// Byte suffix that terminates an IMAP literal.
  static const List<String> imapLiteralSuffixBytes = <String>[
    'imap',
    'literal_suffix_bytes',
  ];

  /// Default atom feed path of a public-inbox list.
  static const List<String> publicInboxDefaultAtomPath = <String>[
    'public_inbox',
    'default_atom_path',
  ];

  /// Suffix of a public-inbox thread archive.
  static const List<String> publicInboxThreadPathSuffix = <String>[
    'public_inbox',
    'thread_path_suffix',
  ];

  /// Marker that makes an XML document unsafe to parse.
  static const List<String> discoveryDoctypeMarker = <String>[
    'discovery',
    'doctype_marker',
  ];

  /// Autoconfiguration subdomain template.
  static const List<String> discoveryAutoconfigSubdomainTemplate = <String>[
    'discovery',
    'autoconfig_subdomain_template',
  ];

  /// Autodiscover subdomain template.
  static const List<String> discoveryAutodiscoverSubdomainTemplate = <String>[
    'discovery',
    'autodiscover_subdomain_template',
  ];

  /// IMAP SRV lookup template.
  static const List<String> discoverySrvImapTemplate = <String>[
    'discovery',
    'srv_imap_template',
  ];

  /// SMTP SRV lookup template.
  static const List<String> discoverySrvSmtpTemplate = <String>[
    'discovery',
    'srv_smtp_template',
  ];

  /// Derived IMAP host template.
  static const List<String> discoveryDerivedImapTemplate = <String>[
    'discovery',
    'derived_imap_template',
  ];

  /// Derived SMTP host template.
  static const List<String> discoveryDerivedSmtpTemplate = <String>[
    'discovery',
    'derived_smtp_template',
  ];

  /// Well-known autoconfiguration path.
  static const List<String> discoveryAutoconfigWellKnownPath = <String>[
    'discovery',
    'autoconfig_well_known_path',
  ];

  /// Mail autoconfiguration path.
  static const List<String> discoveryAutoconfigMailPath = <String>[
    'discovery',
    'autoconfig_mail_path',
  ];

  /// Autodiscover path.
  static const List<String> discoveryAutodiscoverPath = <String>[
    'discovery',
    'autodiscover_path',
  ];

  /// RFC 8414 metadata path template.
  static const List<String> oauthRfc8414PathTemplate = <String>[
    'oauth',
    'rfc8414_path_template',
  ];

  /// Placeholder for the issuer path in metadata templates.
  static const List<String> oauthPathPlaceholder = <String>[
    'oauth',
    'path_placeholder',
  ];

  /// OpenID Connect metadata path template.
  static const List<String> oauthOpenIdPathTemplate = <String>[
    'oauth',
    'openid_path_template',
  ];

  /// Metadata field naming the issuer.
  static const List<String> oauthIssuerField = <String>[
    'oauth',
    'issuer_field',
  ];

  /// Metadata field naming the authorization endpoint.
  static const List<String> oauthAuthorizationEndpointField = <String>[
    'oauth',
    'authorization_endpoint_field',
  ];

  /// Metadata field naming the token endpoint.
  static const List<String> oauthTokenEndpointField = <String>[
    'oauth',
    'token_endpoint_field',
  ];

  /// Metadata field naming the optional registration endpoint.
  static const List<String> oauthRegistrationEndpointField = <String>[
    'oauth',
    'registration_endpoint_field',
  ];

  /// Metadata field listing supported scopes.
  static const List<String> oauthScopesField = <String>[
    'oauth',
    'scopes_field',
  ];

  /// Metadata field listing supported PKCE methods.
  static const List<String> oauthPkceMethodsField = <String>[
    'oauth',
    'pkce_methods_field',
  ];

  /// PKCE method value required by this client.
  static const List<String> oauthPkceMethodS256 = <String>[
    'oauth',
    'pkce_method_s256',
  ];

  /// Failure code for an issuer outside the document origin.
  static const List<String> oauthErrorCodeIssuerMismatch = <String>[
    'oauth',
    'error_issuer_mismatch',
  ];

  /// Failure code for a metadata document without the required PKCE method.
  static const List<String> oauthErrorCodeUnsupportedPkce = <String>[
    'oauth',
    'error_unsupported_pkce',
  ];

  /// Failure code for missing issuer or endpoint metadata.
  static const List<String> oauthErrorCodeDiscoveryIncomplete = <String>[
    'oauth',
    'error_discovery_incomplete',
  ];

  /// Failure code for a plaintext remote origin or endpoint.
  static const List<String> oauthErrorCodeInsecureTransport = <String>[
    'oauth',
    'error_insecure_transport',
  ];

  /// Failure code for a redirect outside the document origin.
  static const List<String> oauthErrorCodeUnsafeRedirect = <String>[
    'oauth',
    'error_unsafe_redirect',
  ];

  /// Failure code for a body above the declarative byte limit.
  static const List<String> oauthErrorCodeOversizedDocument = <String>[
    'oauth',
    'error_oversized_document',
  ];

  /// Failure code for a control character in an untrusted field.
  static const List<String> oauthErrorCodeUnsafeControlCharacter = <String>[
    'oauth',
    'error_unsafe_control_character',
  ];

  /// Failure code for malformed or mistyped metadata.
  static const List<String> oauthErrorCodeInvalidDocument = <String>[
    'oauth',
    'error_invalid_document',
  ];

  /// Failure code for a metadata fetch that produced no document.
  static const List<String> oauthErrorCodeDiscoveryFailed = <String>[
    'oauth',
    'error_discovery_failed',
  ];

  /// Failure code for an invalid discovery domain.
  static const List<String> oauthErrorCodeInvalidDomain = <String>[
    'oauth',
    'error_invalid_domain',
  ];

  /// Registration field listing permitted redirect URIs.
  static const List<String> oauthRegistrationRedirectUrisField = <String>[
    'oauth',
    'registration_redirect_uris_field',
  ];

  /// Registration field naming the token endpoint auth method.
  static const List<String> oauthRegistrationAuthMethodField = <String>[
    'oauth',
    'registration_token_endpoint_auth_method_field',
  ];

  /// Registration field listing granted OAuth flows.
  static const List<String> oauthRegistrationGrantTypesField = <String>[
    'oauth',
    'registration_grant_types_field',
  ];

  /// Registration field listing response types.
  static const List<String> oauthRegistrationResponseTypesField = <String>[
    'oauth',
    'registration_response_types_field',
  ];

  /// Registration field naming requested scopes.
  static const List<String> oauthRegistrationScopeField = <String>[
    'oauth',
    'registration_scope_field',
  ];

  /// Registration response field holding the generated identifier.
  static const List<String> oauthRegistrationClientIdField = <String>[
    'oauth',
    'registration_client_id_field',
  ];

  /// Registration response field holding an optional client secret.
  static const List<String> oauthRegistrationClientSecretField = <String>[
    'oauth',
    'registration_client_secret_field',
  ];

  /// Public-client token endpoint auth method value.
  static const List<String> oauthRegistrationAuthMethodNone = <String>[
    'oauth',
    'registration_auth_method_none',
  ];

  /// Confidential-client auth method used only as a rejected test value.
  static const List<String> oauthRegistrationAuthMethodConfidential = <String>[
    'oauth',
    'registration_auth_method_confidential',
  ];

  /// Authorization code grant type value.
  static const List<String> oauthRegistrationGrantTypeCode = <String>[
    'oauth',
    'registration_grant_type_code',
  ];

  /// Authorization code response type value.
  static const List<String> oauthRegistrationResponseTypeCode = <String>[
    'oauth',
    'registration_response_type_code',
  ];

  /// Failure code for a request with no registration endpoint.
  static const List<String> oauthErrorCodeRegistrationMissingEndpoint =
      <String>['oauth', 'error_registration_missing_endpoint'];

  /// Failure code for a plaintext registration endpoint.
  static const List<String> oauthErrorCodeRegistrationInsecureTransport =
      <String>['oauth', 'error_registration_insecure_transport'];

  /// Failure code for a registration redirect outside the endpoint origin.
  static const List<String> oauthErrorCodeRegistrationUnsafeRedirect = <String>[
    'oauth',
    'error_registration_unsafe_redirect',
  ];

  /// Failure code for an oversized registration document.
  static const List<String> oauthErrorCodeRegistrationOversizedDocument =
      <String>['oauth', 'error_registration_oversized_document'];

  /// Failure code for a control character in a registration document.
  static const List<String> oauthErrorCodeRegistrationControlCharacter =
      <String>['oauth', 'error_registration_unsafe_control_character'];

  /// Failure code for malformed registration JSON.
  static const List<String> oauthErrorCodeRegistrationInvalidDocument =
      <String>['oauth', 'error_registration_invalid_document'];

  /// Failure code for a registration response without a client identifier.
  static const List<String> oauthErrorCodeRegistrationMissingClientId =
      <String>['oauth', 'error_registration_missing_client_id'];

  /// Failure code for an unsupported token endpoint auth method.
  static const List<String> oauthErrorCodeRegistrationUnsupportedAuthMethod =
      <String>['oauth', 'error_registration_unsupported_auth_method'];

  /// Failure code for a registration endpoint outside the issuer origin.
  static const List<String> oauthErrorCodeRegistrationOriginMismatch = <String>[
    'oauth',
    'error_registration_origin_mismatch',
  ];

  /// Failure code for a failed registration transport.
  static const List<String> oauthErrorCodeRegistrationTransportFailed =
      <String>['oauth', 'error_registration_transport_failed'];

  /// Authorization field naming the response type.
  static const List<String> oauthAuthorizationResponseTypeField = <String>[
    'oauth',
    'authorization_response_type_field',
  ];

  /// Authorization field naming the client identifier.
  static const List<String> oauthAuthorizationClientIdField = <String>[
    'oauth',
    'authorization_client_id_field',
  ];

  /// Authorization field naming the redirect URI.
  static const List<String> oauthAuthorizationRedirectUriField = <String>[
    'oauth',
    'authorization_redirect_uri_field',
  ];

  /// Authorization field naming the requested scopes.
  static const List<String> oauthAuthorizationScopeField = <String>[
    'oauth',
    'authorization_scope_field',
  ];

  /// Authorization field carrying the client state.
  static const List<String> oauthAuthorizationStateField = <String>[
    'oauth',
    'authorization_state_field',
  ];

  /// Authorization field carrying the PKCE challenge.
  static const List<String> oauthAuthorizationChallengeField = <String>[
    'oauth',
    'authorization_code_challenge_field',
  ];

  /// Authorization field naming the PKCE challenge method.
  static const List<String> oauthAuthorizationChallengeMethodField = <String>[
    'oauth',
    'authorization_code_challenge_method_field',
  ];

  /// Token request field carrying the authorization code.
  static const List<String> oauthTokenCodeField = <String>[
    'oauth',
    'authorization_code_field',
  ];

  /// Token request field carrying the PKCE verifier.
  static const List<String> oauthTokenVerifierField = <String>[
    'oauth',
    'authorization_code_verifier_field',
  ];

  /// Token request field naming the grant type.
  static const List<String> oauthTokenGrantTypeField = <String>[
    'oauth',
    'authorization_grant_type_field',
  ];

  /// Token request field naming the client identifier.
  static const List<String> oauthTokenClientIdField = <String>[
    'oauth',
    'token_client_id_field',
  ];

  /// Token request field naming an optional client secret.
  static const List<String> oauthTokenClientSecretField = <String>[
    'oauth',
    'token_client_secret_field',
  ];

  /// Token request field naming the redirect URI.
  static const List<String> oauthTokenRedirectUriField = <String>[
    'oauth',
    'token_redirect_uri_field',
  ];

  /// Token response field holding the access token.
  static const List<String> oauthTokenAccessTokenField = <String>[
    'oauth',
    'token_access_token_field',
  ];

  /// Token response field holding a refresh token.
  static const List<String> oauthTokenRefreshTokenField = <String>[
    'oauth',
    'token_refresh_token_field',
  ];

  /// Token response field holding the lifetime in seconds.
  static const List<String> oauthTokenExpiresInField = <String>[
    'oauth',
    'token_expires_in_field',
  ];

  /// Stored token field holding the expiry timestamp.
  static const List<String> oauthStoredTokenExpiryField = <String>[
    'oauth',
    'stored_token_expiry_field',
  ];

  /// Failure code for a plaintext token endpoint.
  static const List<String> oauthErrorCodeTokenInsecureTransport = <String>[
    'oauth',
    'error_token_insecure_transport',
  ];

  /// Failure code for a token redirect outside the token endpoint origin.
  static const List<String> oauthErrorCodeTokenUnsafeRedirect = <String>[
    'oauth',
    'error_token_unsafe_redirect',
  ];

  /// Failure code for an oversized token document.
  static const List<String> oauthErrorCodeTokenOversizedDocument = <String>[
    'oauth',
    'error_token_oversized_document',
  ];

  /// Failure code for a control character in a token document.
  static const List<String> oauthErrorCodeTokenControlCharacter = <String>[
    'oauth',
    'error_token_unsafe_control_character',
  ];

  /// Failure code for malformed token JSON.
  static const List<String> oauthErrorCodeTokenInvalidDocument = <String>[
    'oauth',
    'error_token_invalid_document',
  ];

  /// Failure code for a token response without an access token.
  static const List<String> oauthErrorCodeTokenMissingAccessToken = <String>[
    'oauth',
    'error_token_missing_access_token',
  ];

  /// Failure code for a redemption without a matching verifier.
  static const List<String> oauthErrorCodeTokenMissingVerifier = <String>[
    'oauth',
    'error_token_missing_verifier',
  ];

  /// Failure code for a failed token transport.
  static const List<String> oauthErrorCodeTokenTransportFailed = <String>[
    'oauth',
    'error_token_transport_failed',
  ];

  /// Failure code when no configuration-driven flow was supplied.
  static const List<String> oauthErrorCodeNoConfiguredFlow = <String>[
    'oauth',
    'error_no_configured_flow',
  ];

  /// Failure code for a corrupt token read from the keychain.
  static const List<String> oauthErrorCodeCorruptCredential = <String>[
    'oauth',
    'error_corrupt_credential',
  ];

  /// Failure code for a rejected configured OAuth exchange.
  static const List<String> oauthErrorCodeOAuthFailed = <String>[
    'oauth',
    'error_oauth_failed',
  ];

  /// Failure code for a keychain operation in the configured flow.
  static const List<String> oauthErrorCodeVaultStorageFailed = <String>[
    'oauth',
    'error_vault_storage_failed',
  ];

  /// Separator used to join scopes in an OAuth parameter.
  static const List<String> oauthScopeSeparator = <String>[
    'oauth',
    'scope_separator',
  ];

  /// Padding marker removed from a base64url PKCE value.
  static const List<String> oauthPkcePaddingMarker = <String>[
    'oauth',
    'pkce_padding_marker',
  ];

  /// Number of random bytes behind one PKCE verifier.
  static const List<String> oauthPkceVerifierBytes = <String>[
    'oauth',
    'pkce_verifier_bytes',
  ];

  /// Deadline for an OAuth token request in milliseconds.
  static const List<String> oauthTokenHttpTimeoutMs = <String>[
    'oauth',
    'token_http_timeout_ms',
  ];

  /// Largest OAuth token document accepted from a server.
  static const List<String> oauthTokenMaxDocumentBytes = <String>[
    'oauth',
    'token_max_document_bytes',
  ];

  /// Number of redirects allowed while redeeming an authorization code.
  static const List<String> oauthTokenRedirectBudget = <String>[
    'oauth',
    'token_redirect_budget',
  ];

  /// Key template for a configured OAuth token in the keychain.
  static const List<String> oauthConfiguredTokenKeyTemplate = <String>[
    'oauth',
    'configured_token_key_template',
  ];

  /// Key template for a registered client secret in the keychain.
  static const List<String> oauthClientSecretKeyTemplate = <String>[
    'oauth',
    'configured_client_secret_key_template',
  ];

  /// Placeholder name replaced by the issuer in a key template.
  static const List<String> oauthTemplateIssuerPlaceholder = <String>[
    'oauth',
    'template_issuer_placeholder',
  ];

  /// TLS URI scheme required for every remote OAuth endpoint.
  static const List<String> oauthSecureScheme = <String>[
    'oauth',
    'secure_scheme',
  ];

  /// Plaintext URI scheme used by hostile input tests.
  static const List<String> oauthInsecureScheme = <String>[
    'oauth',
    'insecure_scheme',
  ];

  /// Whether the OAuth client accepts plaintext only on loopback fixtures.
  static const List<String> oauthAllowLoopbackPlaintextFixtures = <String>[
    'oauth',
    'allow_loopback_plaintext_fixtures',
  ];

  /// Registration path used by local fixtures.
  static const List<String> oauthRegistrationFixturePath = <String>[
    'oauth',
    'registration_test_path',
  ];

  /// Redirect URI used by local OAuth fixtures.
  static const List<String> oauthFixtureRedirectUri = <String>[
    'oauth',
    'fixture_redirect_uri',
  ];

  /// Authorization path used by local OAuth fixtures.
  static const List<String> oauthAuthorizationFixturePath = <String>[
    'oauth',
    'authorization_test_path',
  ];

  /// Token path used by local OAuth fixtures.
  static const List<String> oauthTokenFixturePath = <String>[
    'oauth',
    'token_test_path',
  ];

  /// Domain used by local OAuth fixtures.
  static const List<String> oauthFixtureDomain = <String>[
    'oauth',
    'fixture_domain',
  ];

  /// Domain used by hostile cross-origin OAuth fixtures.
  static const List<String> oauthAlternateDomain = <String>[
    'oauth',
    'alternate_domain',
  ];

  /// Scope requested by local OAuth fixtures.
  static const List<String> oauthFixtureScope = <String>[
    'oauth',
    'fixture_scope',
  ];

  /// Failure code for a bearer credential without an endpoint declaration.
  static const List<String> oauthErrorXoauth2NotDeclared = <String>[
    'oauth',
    'error_xoauth2_not_declared',
  ];

  /// Code of the registration stage of a front-end session.
  static const List<String> oauthFrontendStageRegistering = <String>[
    'oauth',
    'frontend_stage_registering',
  ];

  /// Code of the browser stage of a front-end session.
  static const List<String> oauthFrontendStageAwaitingBrowser = <String>[
    'oauth',
    'frontend_stage_awaiting_browser',
  ];

  /// Code of the redemption stage of a front-end session.
  static const List<String> oauthFrontendStageRedeeming = <String>[
    'oauth',
    'frontend_stage_redeeming',
  ];

  /// Code of the stored stage of a front-end session.
  static const List<String> oauthFrontendStageStored = <String>[
    'oauth',
    'frontend_stage_stored',
  ];

  /// Code of a cancelled front-end session.
  static const List<String> oauthFrontendStageCancelled = <String>[
    'oauth',
    'frontend_stage_cancelled',
  ];

  /// Code of a failed front-end session.
  static const List<String> oauthFrontendStageFailed = <String>[
    'oauth',
    'frontend_stage_failed',
  ];

  /// Failure code for a redirect whose state does not match the session.
  static const List<String> oauthFrontendErrorStateMismatch = <String>[
    'oauth',
    'frontend_error_state_mismatch',
  ];

  /// Failure code for a redirect outside the session listener.
  static const List<String> oauthFrontendErrorUnsafeRedirect = <String>[
    'oauth',
    'frontend_error_unsafe_redirect',
  ];

  /// Failure code for a redirect without a usable authorization code.
  static const List<String> oauthFrontendErrorInvalidRedirect = <String>[
    'oauth',
    'frontend_error_invalid_redirect',
  ];

  /// Failure code for a browser that cannot open the authorization URI.
  static const List<String> oauthFrontendErrorBrowserFailed = <String>[
    'oauth',
    'frontend_error_browser_failed',
  ];

  /// Failure code for a public client that could not be registered.
  static const List<String> oauthFrontendErrorRegistrationFailed = <String>[
    'oauth',
    'frontend_error_registration_failed',
  ];

  /// Path of the loopback authorization redirect.
  static const List<String> oauthFrontendRedirectPath = <String>[
    'oauth',
    'frontend_redirect_path',
  ];

  /// Response body returned to the browser after a redirect.
  static const List<String> oauthFrontendRedirectResponse = <String>[
    'oauth',
    'frontend_redirect_response',
  ];

  /// Content type returned to the browser after a redirect.
  static const List<String> oauthFrontendRedirectContentType = <String>[
    'oauth',
    'frontend_redirect_content_type',
  ];

  /// Prefix of a generated authorization state.
  static const List<String> oauthFrontendStatePrefix = <String>[
    'oauth',
    'frontend_state_prefix',
  ];

  /// Number of random bytes behind one authorization state.
  static const List<String> oauthFrontendStateBytes = <String>[
    'oauth',
    'frontend_state_bytes',
  ];

  /// Placeholder replaced by the browser URI in the launch command.
  static const List<String> oauthFrontendBrowserUrlPlaceholder = <String>[
    'oauth',
    'frontend_browser_url_placeholder',
  ];

  /// Query field carrying an authorization error from the issuer.
  static const List<String> oauthFrontendAuthorizationErrorField = <String>[
    'oauth',
    'frontend_authorization_error_field',
  ];

  /// Value that reports a user-cancelled authorization.
  static const List<String> oauthFrontendCancelledValue = <String>[
    'oauth',
    'frontend_authorization_cancelled_value',
  ];

  /// Content type of a token request document.
  static const List<String> oauthTokenContentType = <String>[
    'oauth',
    'token_content_type',
  ];

  /// Content type of a registration request document.
  static const List<String> oauthRegistrationContentType = <String>[
    'oauth',
    'registration_content_type',
  ];

  /// Mapping of operating system names to browser launch commands.
  static const List<String> oauthFrontendBrowserCommands = <String>[
    'oauth',
    'frontend_browser_commands',
  ];

  /// Identifier of the typed registration request sent to the engine.
  static const List<String> oauthFrontendEngineRequestId = <String>[
    'oauth',
    'frontend_engine_request_id',
  ];

  /// Key of the stage in structured front-end output.
  static const List<String> oauthFrontendOutputStage = <String>[
    'oauth',
    'frontend_output_stage',
  ];

  /// Key of the failure code in structured front-end output.
  static const List<String> oauthFrontendOutputFailure = <String>[
    'oauth',
    'frontend_output_failure',
  ];

  /// Environment that selects the loopback acceptance browser.
  static const List<String> oauthFrontendAcceptanceBrowserEnvironment =
      <String>['oauth', 'frontend_acceptance_browser_environment'];

  /// Value that selects the loopback acceptance browser.
  static const List<String> oauthFrontendAcceptanceBrowserLoopback = <String>[
    'oauth',
    'frontend_acceptance_browser_loopback',
  ];

  /// Environment that supplies the address for acceptance OAuth setup.
  static const List<String> oauthFrontendAcceptanceEmailEnvironment = <String>[
    'oauth',
    'frontend_acceptance_email_environment',
  ];

  /// Key of an OAuth stage in compiled client acceptance output.
  static const List<String> oauthFrontendAcceptanceStageKey = <String>[
    'oauth',
    'frontend_acceptance_stage_key',
  ];

  /// Key of an OAuth failure in compiled client acceptance output.
  static const List<String> oauthFrontendAcceptanceFailureKey = <String>[
    'oauth',
    'frontend_acceptance_failure_key',
  ];

  /// Authentication token published by a loopback fixture.
  static const List<String> oauthFrontendFixtureAuthentication = <String>[
    'oauth',
    'frontend_fixture_authentication',
  ];

  /// Client identifier published by a loopback fixture.
  static const List<String> oauthFrontendFixtureClientId = <String>[
    'oauth',
    'frontend_fixture_client_id',
  ];

  /// Number of random bytes in a loopback fixture code.
  static const List<String> oauthFrontendFixtureCodeBytes = <String>[
    'oauth',
    'frontend_fixture_code_bytes',
  ];

  /// Local part of the address used by loopback acceptance runs.
  static const List<String> oauthFrontendFixtureEmailLocalPart = <String>[
    'oauth',
    'frontend_fixture_email_local_part',
  ];

  /// Content type of the autoconfiguration fixture document.
  static const List<String> oauthFrontendAutoconfigContentType = <String>[
    'oauth',
    'frontend_autoconfig_content_type',
  ];

  /// Placeholder for the host in the autoconfiguration fixture.
  static const List<String> oauthFrontendAutoconfigHostPlaceholder = <String>[
    'oauth',
    'frontend_autoconfig_host_placeholder',
  ];

  /// Placeholder for the port in the autoconfiguration fixture.
  static const List<String> oauthFrontendAutoconfigPortPlaceholder = <String>[
    'oauth',
    'frontend_autoconfig_port_placeholder',
  ];

  /// Placeholder for the authentication value in the autoconfiguration fixture.
  static const List<String> oauthFrontendAutoconfigAuthenticationPlaceholder =
      <String>['oauth', 'frontend_autoconfig_authentication_placeholder'];

  /// Autoconfiguration document served by a loopback acceptance fixture.
  static const List<String> oauthFrontendAutoconfigTemplate = <String>[
    'oauth',
    'frontend_autoconfig_template',
  ];

  /// System resolver configuration path.
  static const List<String> dnsSystemConfigPath = <String>[
    'dns',
    'system_config_path',
  ];

  /// Marker of a nameserver line.
  static const List<String> dnsNameserverMarker = <String>[
    'dns',
    'nameserver_marker',
  ];

  /// Terminating byte of a DNS name label.
  static const List<String> dnsNameTerminatorByte = <String>[
    'dns',
    'name_terminator_byte',
  ];

  /// Default port for plaintext IMAP before STARTTLS.
  static const List<String> networkImapDefaultPort = <String>[
    'network',
    'imap_default_port',
  ];

  /// Default port for implicit TLS IMAP.
  static const List<String> networkImapsDefaultPort = <String>[
    'network',
    'imaps_default_port',
  ];

  /// Default port for SMTP submission over implicit TLS.
  static const List<String> networkSmtpSubmissionDefaultPort = <String>[
    'network',
    'smtp_submission_default_port',
  ];

  /// Default port for SMTP submission before STARTTLS.
  static const List<String> networkSmtpSubmissionStarttlsPort = <String>[
    'network',
    'smtp_submission_starttls_port',
  ];

  /// Default UDP port of a DNS resolver.
  static const List<String> networkDnsServerPort = <String>[
    'network',
    'dns_server_port',
  ];

  /// HTTP deadline used by loopback access fixtures.
  static const List<String> fixtureHttpTimeoutMilliseconds = <String>[
    'fixture',
    'http_timeout_ms',
  ];

  /// Largest autoconfiguration document used by access fixtures.
  static const List<String> fixtureMaxDocumentBytes = <String>[
    'fixture',
    'max_document_bytes',
  ];

  /// Redirect budget used by access fixtures.
  static const List<String> fixtureRedirectBudget = <String>[
    'fixture',
    'redirect_budget',
  ];

  /// DNS deadline used by access fixtures.
  static const List<String> fixtureDnsTimeoutMilliseconds = <String>[
    'fixture',
    'dns_timeout_ms',
  ];

  /// Fixture channel identifier used by local acceptance profiles.
  static const List<String> fixtureDefaultListId = <String>[
    'fixture',
    'default_list_id',
  ];

  /// Workspace-relative location of the declarative access policy.
  static const List<String> networkAccessPolicyLocation = <String>[
    'network',
    'access_policy_location',
  ];

  /// Separator between purge digest records.
  static const List<String> purgeDigestRecordSeparator = <String>[
    'purge',
    'digest_record_separator',
  ];

  /// Marker replaced by a channel identifier in a statement.
  static const List<String> sqlChannelIdMarker = <String>[
    'sql',
    'channel_id_marker',
  ];

  /// Marker replaced by a stored cursor value in a statement.
  static const List<String> sqlCursorValueMarker = <String>[
    'sql',
    'cursor_value_marker',
  ];

  /// Folder holding standalone SQL statement resources.
  static const List<String> sqlDirectoryName = <String>[
    'sql',
    'directory_name',
  ];

  /// Extension of a standalone SQL resource.
  static const List<String> sqlExtension = <String>['sql', 'extension'];

  /// Workspace location template of SQL statement resources.
  static const List<String> sqlPackageLocationTemplate = <String>[
    'sql',
    'package_location_template',
  ];

  /// Sibling location template of SQL statement resources.
  static const List<String> sqlSiblingLocationTemplate = <String>[
    'sql',
    'sibling_location_template',
  ];

  /// Name of the standalone schema resource.
  static const List<String> sqlSchemaName = <String>['sql', 'schema_name'];

  /// Marker replaced by a quoted backup path.
  static const List<String> sqlDestinationMarker = <String>[
    'sql',
    'destination_marker',
  ];

  /// Quote used to wrap a backup path.
  static const List<String> sqlQuote = <String>['sql', 'quote'];

  /// Escaped quote used inside a backup path.
  static const List<String> sqlEscapedQuote = <String>['sql', 'escaped_quote'];

  /// Separator between schema statements.
  static const List<String> sqlStatementSeparator = <String>[
    'sql',
    'statement_separator',
  ];

  /// Characters that make an SQL resource key invalid.
  static const List<String> sqlInvalidKeySeparators = <String>[
    'sql',
    'invalid_key_separators',
  ];

  /// Prefix of a Fluent comment line.
  static const List<String> fluentCommentPrefix = <String>[
    'fluent',
    'comment_prefix',
  ];

  /// Marker replaced by a port in a versioned fixture.
  static const List<String> fixturesPortMarker = <String>[
    'fixtures',
    'port_marker',
  ];

  /// Prefix that marks a synthetic thread root in tests.
  static const List<String> testThreadDummyPrefix = <String>[
    'test',
    'thread_dummy_prefix',
  ];

  /// Prefix of a fake move action in tests.
  static const List<String> testMailboxActionPrefixMove = <String>[
    'test',
    'mailbox_action_prefix_move',
  ];

  /// Prefix of a fake seen action in tests.
  static const List<String> testMailboxActionPrefixSeen = <String>[
    'test',
    'mailbox_action_prefix_seen',
  ];

  /// Prefix of a fake expunge action in tests.
  static const List<String> testMailboxActionPrefixExpunge = <String>[
    'test',
    'mailbox_action_prefix_expunge',
  ];

  /// Separator between fields of a fake mailbox action.
  static const List<String> testMailboxActionFieldSeparator = <String>[
    'test',
    'mailbox_action_field_separator',
  ];

  /// Ping command name.
  static const List<String> cliCommandPing = <String>[
    'cli',
    'commands',
    'ping',
  ];

  /// Discovery command name.
  static const List<String> cliCommandDiscover = <String>[
    'cli',
    'commands',
    'discover',
  ];

  /// Sync command name.
  static const List<String> cliCommandSync = <String>[
    'cli',
    'commands',
    'sync',
  ];

  /// Source list command name.
  static const List<String> cliCommandSources = <String>[
    'cli',
    'commands',
    'sources',
  ];

  /// Channel list command name.
  static const List<String> cliCommandChannels = <String>[
    'cli',
    'commands',
    'channels',
  ];

  /// Thread list command name.
  static const List<String> cliCommandList = <String>[
    'cli',
    'commands',
    'list',
  ];

  /// Thread display command name.
  static const List<String> cliCommandShow = <String>[
    'cli',
    'commands',
    'show',
  ];

  /// Search command name.
  static const List<String> cliCommandSearch = <String>[
    'cli',
    'commands',
    'search',
  ];

  /// Conversation command name.
  static const List<String> cliCommandThread = <String>[
    'cli',
    'commands',
    'thread',
  ];

  /// Reply command name.
  static const List<String> cliCommandReply = <String>[
    'cli',
    'commands',
    'reply',
  ];

  /// Import command name.
  static const List<String> cliCommandImport = <String>[
    'cli',
    'commands',
    'import',
  ];

  /// Triage command name.
  static const List<String> cliCommandTriage = <String>[
    'cli',
    'commands',
    'triage',
  ];

  /// Connect command name.
  static const List<String> cliCommandConnect = <String>[
    'cli',
    'commands',
    'connect',
  ];

  /// Account list command name.
  static const List<String> cliCommandAccounts = <String>[
    'cli',
    'commands',
    'accounts',
  ];

  /// Audit command name.
  static const List<String> cliCommandAudit = <String>[
    'cli',
    'commands',
    'audit',
  ];

  /// Plugin governance command name.
  static const List<String> cliCommandPlugins = <String>[
    'cli',
    'commands',
    'plugins',
  ];

  /// Read flag name.
  static const List<String> cliBooleanOptionRead = <String>[
    'cli',
    'boolean_options',
    'read',
  ];

  /// Unread flag name.
  static const List<String> cliBooleanOptionUnread = <String>[
    'cli',
    'boolean_options',
    'unread',
  ];

  /// Star flag name.
  static const List<String> cliBooleanOptionStar = <String>[
    'cli',
    'boolean_options',
    'star',
  ];

  /// Unstar flag name.
  static const List<String> cliBooleanOptionUnstar = <String>[
    'cli',
    'boolean_options',
    'unstar',
  ];

  /// Database option name.
  static const List<String> cliValueOptionDatabase = <String>[
    'cli',
    'value_options',
    'database',
  ];

  /// Blob folder option name.
  static const List<String> cliValueOptionBlobs = <String>[
    'cli',
    'value_options',
    'blobs',
  ];

  /// Catalogue option name.
  static const List<String> cliValueOptionCatalogue = <String>[
    'cli',
    'value_options',
    'catalogue',
  ];

  /// Source option name.
  static const List<String> cliValueOptionSource = <String>[
    'cli',
    'value_options',
    'source',
  ];

  /// Reply body option name.
  static const List<String> cliValueOptionBody = <String>[
    'cli',
    'value_options',
    'body',
  ];

  /// Transfer format option name.
  static const List<String> cliValueOptionFormat = <String>[
    'cli',
    'value_options',
    'format',
  ];

  /// Audit snapshot option name.
  static const List<String> cliValueOptionSnapshot = <String>[
    'cli',
    'value_options',
    'snapshot',
  ];

  /// Rejected password option name used by a CLI regression test.
  static const List<String> cliValueOptionPassword = <String>[
    'cli',
    'value_options',
    'password',
  ];

  /// Identifier used for CLI request markers.
  static const List<String> cliRequestMarkerCommand = <String>[
    'cli',
    'request_markers',
    'command',
  ];

  /// Identifier used for the CLI profile open request.
  static const List<String> cliRequestMarkerOpen = <String>[
    'cli',
    'request_markers',
    'open',
  ];

  /// Identifier used for the CLI discovery request.
  static const List<String> cliRequestMarkerDiscover = <String>[
    'cli',
    'request_markers',
    'discover',
  ];

  /// Identifier used for the CLI connect request.
  static const List<String> cliRequestMarkerConnect = <String>[
    'cli',
    'request_markers',
    'connect',
  ];

  /// Profile open request identifier.
  static const List<String> appRequestOpenProfile = <String>[
    'app',
    'requests',
    'open_profile',
  ];

  /// Startup marker for the compiled client.
  static const List<String> appRequestReady = <String>[
    'app',
    'requests',
    'ready',
  ];

  /// Channel marker in acceptance output.
  static const List<String> appRequestChannel = <String>[
    'app',
    'requests',
    'channel',
  ];

  /// Topic count marker in acceptance output.
  static const List<String> appRequestTopics = <String>[
    'app',
    'requests',
    'topics',
  ];

  /// Account setup gate marker.
  static const List<String> appRequestSetupRequired = <String>[
    'app',
    'requests',
    'setup_required',
  ];

  /// Startup failure marker in acceptance output.
  static const List<String> appRequestFailure = <String>[
    'app',
    'requests',
    'failure',
  ];

  /// Source list request identifier.
  static const List<String> appRequestListSources = <String>[
    'app',
    'requests',
    'list_sources',
  ];

  /// Source add request identifier.
  static const List<String> appRequestAddSource = <String>[
    'app',
    'requests',
    'add_source',
  ];

  /// Source remove request identifier.
  static const List<String> appRequestRemoveSource = <String>[
    'app',
    'requests',
    'remove_source',
  ];

  /// Transfer rule request identifier.
  static const List<String> appRequestRunTransferRules = <String>[
    'app',
    'requests',
    'run_transfer_rules',
  ];

  /// Imported count marker.
  static const List<String> appRequestTransferImported = <String>[
    'app',
    'requests',
    'transfer_imported',
  ];

  /// Exported count marker.
  static const List<String> appRequestTransferExported = <String>[
    'app',
    'requests',
    'transfer_exported',
  ];

  /// Settings baseline marker.
  static const List<String> appRequestSettings = <String>[
    'app',
    'requests',
    'settings',
  ];

  /// Settings style marker.
  static const List<String> appRequestSettingsStyle = <String>[
    'app',
    'requests',
    'settings_style',
  ];

  /// Settings account count marker.
  static const List<String> appRequestSettingsAccounts = <String>[
    'app',
    'requests',
    'settings_accounts',
  ];

  /// Settings list count marker.
  static const List<String> appRequestSettingsLists = <String>[
    'app',
    'requests',
    'settings_lists',
  ];

  /// Settings channel count marker.
  static const List<String> appRequestSettingsChannels = <String>[
    'app',
    'requests',
    'settings_channels',
  ];

  /// Settings sync stage marker.
  static const List<String> appRequestSettingsSync = <String>[
    'app',
    'requests',
    'settings_sync',
  ];

  /// Channel list request identifier.
  static const List<String> appRequestListChannels = <String>[
    'app',
    'requests',
    'list_channels',
  ];

  /// Topic list request identifier.
  static const List<String> appRequestListThreads = <String>[
    'app',
    'requests',
    'list_threads',
  ];

  /// Conversation request identifier.
  static const List<String> appRequestShowThread = <String>[
    'app',
    'requests',
    'show_thread',
  ];

  /// Account list request identifier.
  static const List<String> appRequestListAccounts = <String>[
    'app',
    'requests',
    'list_accounts',
  ];

  /// Account discovery request identifier.
  static const List<String> appRequestDiscoverAccount = <String>[
    'app',
    'requests',
    'discover_account',
  ];

  /// Account connect request identifier.
  static const List<String> appRequestConnectAccount = <String>[
    'app',
    'requests',
    'connect_account',
  ];

  /// Key of a named acceptance phase in compiled-client output.
  static const List<String> appRequestPluginGovernance = <String>[
    'app',
    'requests',
    'plugin_governance',
  ];

  /// Plugin declaration marker.
  static const List<String> appRequestPluginDeclaration = <String>[
    'app',
    'requests',
    'plugin_declaration',
  ];

  /// Plugin capability marker.
  static const List<String> appRequestPluginCapability = <String>[
    'app',
    'requests',
    'plugin_capability',
  ];

  /// Plugin declaration count marker that ends one governance report.
  static const List<String> appRequestPluginDeclarationCount = <String>[
    'app',
    'requests',
    'plugin_declaration_count',
  ];

  /// Acceptance phase marker.
  static const List<String> appRequestAcceptancePhase = <String>[
    'app',
    'requests',
    'acceptance_phase',
  ];

  /// Name of the acceptance directory phase.
  static const List<String> appAcceptancePhaseAcceptanceDirectory = <String>[
    'app',
    'acceptance_phases',
    'acceptance_directory',
  ];

  /// Name of the widget binding phase.
  static const List<String> appAcceptancePhaseBinding = <String>[
    'app',
    'acceptance_phases',
    'binding',
  ];

  /// Name of the startup resource phase.
  static const List<String> appAcceptancePhaseStartupResources = <String>[
    'app',
    'acceptance_phases',
    'startup_resources',
  ];

  /// Name of the asset bundle phase.
  static const List<String> appAcceptancePhaseAssetBundle = <String>[
    'app',
    'acceptance_phases',
    'asset_bundle',
  ];

  /// Name of the profile seeding phase.
  static const List<String> appAcceptancePhaseSeedProfile = <String>[
    'app',
    'acceptance_phases',
    'seed_profile',
  ];

  /// Name of the engine start phase.
  static const List<String> appAcceptancePhaseEngineStart = <String>[
    'app',
    'acceptance_phases',
    'engine_start',
  ];

  /// Name of the profile open phase.
  static const List<String> appAcceptancePhaseProfileOpen = <String>[
    'app',
    'acceptance_phases',
    'profile_open',
  ];

  /// Name of the declarative transfer phase.
  static const List<String> appAcceptancePhaseTransfer = <String>[
    'app',
    'acceptance_phases',
    'transfer',
  ];

  /// Name of the settings baseline phase.
  static const List<String> appAcceptancePhaseSettings = <String>[
    'app',
    'acceptance_phases',
    'settings',
  ];

  /// Name of the plugin governance phase.
  static const List<String> appAcceptancePhasePlugins = <String>[
    'app',
    'acceptance_phases',
    'plugins',
  ];

  /// Name of the widget loading phase.
  static const List<String> appAcceptancePhaseWidgetLoad = <String>[
    'app',
    'acceptance_phases',
    'widget_load',
  ];

  /// Name of the teardown phase.
  static const List<String> appAcceptancePhaseTeardown = <String>[
    'app',
    'acceptance_phases',
    'teardown',
  ];

  /// Status written when an acceptance phase starts.
  static const List<String> appAcceptanceStatusStarting = <String>[
    'app',
    'acceptance_status',
    'starting',
  ];

  /// Status written when an acceptance phase completes.
  static const List<String> appAcceptanceStatusCompleted = <String>[
    'app',
    'acceptance_status',
    'completed',
  ];

  /// Status written when an acceptance phase fails.
  static const List<String> appAcceptanceStatusFailed = <String>[
    'app',
    'acceptance_status',
    'failed',
  ];

  /// Deadline applied to one compiled-client acceptance phase.
  static const List<String> appAcceptanceTimeout = <String>[
    'app',
    'acceptance_timeout_ms',
  ];

  /// Code for an unexpected response type.
  static const List<String> appErrorUnexpectedResponse = <String>[
    'app',
    'error_codes',
    'unexpected_response',
  ];

  /// Code for a failed profile open.
  static const List<String> appErrorProfileOpenFailed = <String>[
    'app',
    'error_codes',
    'profile_open_failed',
  ];

  /// Code for a transport timeout.
  static const List<String> appErrorTransportTimeout = <String>[
    'app',
    'error_codes',
    'transport_timeout',
  ];

  /// Code for a closed transport.
  static const List<String> appErrorTransportClosed = <String>[
    'app',
    'error_codes',
    'transport_closed',
  ];

  /// Code for an uncategorised failure.
  static const List<String> appErrorUnexpectedFailure = <String>[
    'app',
    'error_codes',
    'unexpected_failure',
  ];

  /// Code for a missing open profile.
  static const List<String> appErrorProfileNotOpen = <String>[
    'app',
    'error_codes',
    'profile_not_open',
  ];

  /// Code for a failed channel list.
  static const List<String> appErrorChannelListFailed = <String>[
    'app',
    'error_codes',
    'channel_list_failed',
  ];

  /// Code for a failed topic list.
  static const List<String> appErrorThreadListFailed = <String>[
    'app',
    'error_codes',
    'thread_list_failed',
  ];

  /// Code for a failed conversation.
  static const List<String> appErrorThreadFailed = <String>[
    'app',
    'error_codes',
    'thread_failed',
  ];

  /// Code for unsupported authentication.
  static const List<String> appErrorUnsupportedAuth = <String>[
    'app',
    'error_codes',
    'unsupported_auth',
  ];

  /// Code for an unavailable system keychain.
  static const List<String> appErrorKeychainUnavailable = <String>[
    'app',
    'error_codes',
    'keychain_unavailable',
  ];

  /// Code for a mismatch between the discovered and stored authentication.
  static const List<String> appErrorAuthenticationMismatch = <String>[
    'app',
    'error_codes',
    'authentication_mismatch',
  ];

  /// NNTP group success status.
  static const List<String> statusNntpGroup = <String>['status', 'nntp_group'];

  /// NNTP overview success status.
  static const List<String> statusNntpOverview = <String>[
    'status',
    'nntp_overview',
  ];

  /// NNTP article success status.
  static const List<String> statusNntpArticle = <String>[
    'status',
    'nntp_article',
  ];

  /// NNTP active list success status.
  static const List<String> statusNntpActive = <String>[
    'status',
    'nntp_active',
  ];

  /// NNTP status reported for a local failure.
  static const List<String> statusNntpLocalFailure = <String>[
    'status',
    'nntp_local_failure',
  ];

  /// Number of digits in an NNTP status code.
  static const List<String> statusNntpCodeLength = <String>[
    'status',
    'nntp_code_length',
  ];

  /// Overview status line used by fixtures.
  static const List<String> statusNntpOverviewLine = <String>[
    'status',
    'nntp_overview_line',
  ];

  /// Article status line used by fixtures.
  static const List<String> statusNntpArticleLine = <String>[
    'status',
    'nntp_article_line',
  ];

  /// HTTP success status.
  static const List<String> statusHttpOk = <String>['status', 'http_ok'];

  /// HTTP permanent redirect status.
  static const List<String> statusHttpMovedPermanently = <String>[
    'status',
    'http_moved_permanently',
  ];

  /// HTTP found redirect status.
  static const List<String> statusHttpFound = <String>['status', 'http_found'];

  /// HTTP see other redirect status.
  static const List<String> statusHttpSeeOther = <String>[
    'status',
    'http_see_other',
  ];

  /// HTTP temporary redirect status.
  static const List<String> statusHttpTemporaryRedirect = <String>[
    'status',
    'http_temporary_redirect',
  ];

  /// HTTP permanent redirect status.
  static const List<String> statusHttpPermanentRedirect = <String>[
    'status',
    'http_permanent_redirect',
  ];

  /// Seconds allowed for the engine ready event.
  static const List<String> engineTransportTimeoutSeconds = <String>[
    'engine',
    'transport_timeout_seconds',
  ];

  /// Seconds allowed for an IMAP operation.
  static const List<String> engineImapTimeoutSeconds = <String>[
    'engine',
    'imap_timeout_seconds',
  ];

  /// Seconds allowed for IMAP login verification.
  static const List<String> engineImapLoginTimeoutSeconds = <String>[
    'engine',
    'imap_login_timeout_seconds',
  ];

  /// Seconds allowed for an NNTP command.
  static const List<String> engineNntpTimeoutSeconds = <String>[
    'engine',
    'nntp_timeout_seconds',
  ];

  /// Seconds allowed for a public inbox request.
  static const List<String> enginePublicInboxTimeoutSeconds = <String>[
    'engine',
    'public_inbox_timeout_seconds',
  ];

  /// Seconds allowed for a DNS lookup.
  static const List<String> engineDnsTimeoutSeconds = <String>[
    'engine',
    'dns_timeout_seconds',
  ];

  /// Byte length of a DNS header.
  static const List<String> engineDnsHeaderByteLength = <String>[
    'engine',
    'dns_header_byte_length',
  ];

  /// DNS record type of a service record.
  static const List<String> engineDnsSrvType = <String>[
    'engine',
    'dns_srv_type',
  ];

  /// DNS compression pointer byte.
  static const List<String> engineDnsPointerByte = <String>[
    'engine',
    'dns_pointer_byte',
  ];

  /// Maximum compression jumps in a DNS name.
  static const List<String> engineDnsMaxNameJumps = <String>[
    'engine',
    'dns_max_name_jumps',
  ];

  /// Maximum threads remembered during a Mode C sync.
  static const List<String> engineModeCMaximumRememberedThreads = <String>[
    'engine',
    'mode_c_maximum_remembered_threads',
  ];

  /// Codec written by the retired blob backend.
  static const List<String> engineLegacyBlobCodec = <String>[
    'engine',
    'legacy_blob_codec',
  ];

  /// Largest payload accepted from a legacy row.
  static const List<String> engineLegacyBlobMaximumBytes = <String>[
    'engine',
    'legacy_blob_maximum_bytes',
  ];

  /// Digest characters in each blob directory level.
  static const List<String> engineBlobDirectoryLevelLength = <String>[
    'engine',
    'blob_directory_level_length',
  ];

  /// Directory levels derived from a digest.
  static const List<String> engineBlobDirectoryLevelCount = <String>[
    'engine',
    'blob_directory_level_count',
  ];

  /// Milliseconds SQLite waits for a busy database.
  static const List<String> engineSqliteBusyTimeoutMilliseconds = <String>[
    'engine',
    'sqlite_busy_timeout_milliseconds',
  ];

  /// Journal mode applied to every connection.
  static const List<String> engineSqliteJournalMode = <String>[
    'engine',
    'sqlite_journal_mode',
  ];

  /// Pragma that reads or changes the journal mode.
  static const List<String> engineSqliteJournalModePragma = <String>[
    'engine',
    'sqlite_journal_mode_pragma',
  ];

  /// Pragma that reads or changes the busy timeout.
  static const List<String> engineSqliteBusyTimeoutPragma = <String>[
    'engine',
    'sqlite_busy_timeout_pragma',
  ];

  /// Default maximum depth of a thread subtree.
  static const List<String> engineSubtreeMaxDepth = <String>[
    'engine',
    'subtree_max_depth',
  ];

  /// Option that selects the version whose changelog entry is published.
  static const List<String> versionNewsVersionOption = <String>[
    'version_news',
    'version_option',
  ];

  /// Option that selects a changelog outside the workspace root.
  static const List<String> versionNewsChangelogOption = <String>[
    'version_news',
    'changelog_option',
  ];

  /// Changelog read when no path option is supplied.
  static const List<String> versionNewsDefaultChangelog = <String>[
    'version_news',
    'default_changelog',
  ];

  /// Heading prefix of one released version in the changelog.
  static const List<String> versionNewsVersionHeadingPrefix = <String>[
    'version_news',
    'version_heading_prefix',
  ];

  /// Heading prefix that ends a released version entry.
  static const List<String> versionNewsSectionHeadingPrefix = <String>[
    'version_news',
    'section_heading_prefix',
  ];

  /// Prefix of a version tag in a release workflow.
  static const List<String> versionNewsTagPrefix = <String>[
    'version_news',
    'tag_prefix',
  ];
}
