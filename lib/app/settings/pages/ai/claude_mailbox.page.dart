import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/auth/session_dialogs.dart';
import 'package:nitido/app/settings/widgets/settings_section.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_share.page.dart';
import 'package:nitido/app/transactions/auto_import/widgets/mailbox_notices.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_client.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/sensitive_clipboard.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Connects the app with the mailbox where Claude leaves what it proposes. Off
/// until the user sets it up.
class ClaudeMailboxPage extends StatefulWidget {
  const ClaudeMailboxPage({super.key});

  @override
  State<ClaudeMailboxPage> createState() => _ClaudeMailboxPageState();
}

class _ClaudeMailboxPageState extends State<ClaudeMailboxPage> {
  final _mailbox = AiMailbox.instance;
  final _address = TextEditingController();

  /// What is known is shown while a collect that is running finishes.
  late var _isLoaded = _mailbox.state.value.config != null;
  var _isBusy = false;
  var _showsKeys = false;

  /// What is shared, as of [_summarized].
  Future<Map<String, Object>>? _shared;
  MailboxConfig? _summarized;

  Future<Map<String, Object>> _sharedOf(MailboxConfig config) {
    if (!identical(config, _summarized)) {
      _summarized = config;
      _shared = sharedMailboxCatalog(config);
    }
    return _shared!;
  }

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    await _mailbox.load();
    if (mounted) setState(() => _isLoaded = true);
    // Also shows the last use of Claude
    await _collect(isQuiet: true);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs one thing at a time, and tells if it fails.
  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final t = Translations.of(context);
    try {
      await action();
    } on MailboxException catch (e) {
      _showMessage(mailboxProblemText(t, e.problem));
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Mailbox page');
      _showMessage(t.ai_mailbox.errors.failed);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// With [isQuiet], only what is new is told: the page shows the errors.
  Future<void> _collect({bool isQuiet = false}) async {
    final collection = await _mailbox.collect(isAsked: true);
    if (!mounted || collection == null) return;

    final t = Translations.of(context).ai_mailbox;
    if (collection.added.isNotEmpty) {
      _showMessage(t.collected(n: collection.added.length));
    } else if (!isQuiet && collection.problem == null) {
      _showMessage(t.nothing_new);
    }
  }

  Future<void> _connect() => _run(() async {
    await _mailbox.connect(_address.text);
    await _collect(isQuiet: true);
  });

  /// Before it is connected there is only the keys to delete, and they may be
  /// in Cloudflare or in Claude already.
  Future<void> _deleteKeys() async {
    final t = Translations.of(context).ai_mailbox;
    final isConfirmed = await showDangerDialog(
      context,
      title: t.delete_keys,
      message: t.delete_keys_message,
      confirmText: t.delete_keys,
    );
    if (isConfirmed) await _run(_mailbox.disconnect);
  }

  Future<void> _disconnect() async {
    final t = Translations.of(context).ai_mailbox;
    final isConfirmed = await showDangerDialog(
      context,
      title: t.disconnect,
      message: t.disconnect_message,
      confirmText: t.disconnect,
    );
    if (!isConfirmed || !mounted) return;

    await _run(() async {
      try {
        await _mailbox.disconnect();
      } on MailboxException {
        if (!mounted) return;
        final isForced = await showDangerDialog(
          context,
          title: t.disconnect,
          message: t.disconnect_offline,
          confirmText: t.disconnect_anyway,
        );
        if (isForced) await _mailbox.disconnect(isForced: true);
      }
    });
  }

  Future<void> _copy(String value) async {
    final t = Translations.of(context).ai_mailbox;
    await copySensitive(value);
    _showMessage(t.copied);
  }

  String _date(DateTime date) => DateFormat.yMMMd().add_jm().format(date);

  /// A value that the user takes to Cloudflare or to Claude.
  Widget _value(String label, String value, {String? secret}) {
    var shown = value;
    if (secret != null && !_showsKeys) {
      final end = secret.substring(secret.length - 4);
      shown = value.replaceFirst(secret, '••••••••$end');
    }

    return ListTile(
      title: Text(label),
      subtitle: Text(shown),
      trailing: IconButton(
        icon: const Icon(Icons.copy),
        tooltip: Translations.of(context).ui_actions.copy,
        onPressed: () => _copy(value),
      ),
    );
  }

  Widget _showKeysButton() {
    final t = Translations.of(context).ai_mailbox;

    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => setState(() => _showsKeys = !_showsKeys),
        icon: Icon(_showsKeys ? Icons.visibility_off : Icons.visibility),
        label: Text(_showsKeys ? t.hide : t.show),
      ),
    );
  }

  /// The texts and the fields of a card, that have no padding of their own.
  Widget _inCard(List<Widget> children) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) => Theme(
    data: settingsCardsTheme(context),
    child: Builder(builder: _buildPage),
  );

  Widget _buildPage(BuildContext context) {
    final t = Translations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.ai_mailbox.title)),
      body: !_isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ValueListenableBuilder(
              valueListenable: _mailbox.state,
              builder: (context, state, _) {
                final config = state.config;
                return SettingsPageBody(
                  children: config == null
                      ? _introduction()
                      : config.address == null
                      ? _setup(config)
                      : _connected(context, state, config),
                );
              },
            ),
    );
  }

  List<Widget> _introduction() {
    final t = Translations.of(context).ai_mailbox;

    return [
      SettingsSection(
        children: [
          _inCard([
            const Icon(Icons.hub_outlined, size: 48),
            const SizedBox(height: 16),
            Text(t.intro),
            const SizedBox(height: 12),
            Text(t.intro_server),
          ]),
        ],
      ),
      FilledButton(
        onPressed: _isBusy ? null : () => _run(_mailbox.setUp),
        child: Text(t.start),
      ),
    ];
  }

  List<Widget> _setup(MailboxConfig config) {
    final t = Translations.of(context).ai_mailbox;

    return [
      SettingsSection(
        title: t.steps.server,
        children: [
          _inCard([SelectableText(t.steps.server_help)]),
        ],
      ),
      SettingsSection(
        title: t.steps.keys,
        children: [
          _inCard([Text(t.steps.keys_help)]),
          _value('CLAVE_IA', config.aiKey, secret: config.aiKey),
          _value('CLAVE_APP', config.appKey, secret: config.appKey),
          _showKeysButton(),
        ],
      ),
      SettingsSection(
        title: t.steps.address,
        children: [
          _inCard([
            Text(t.steps.address_help),
            const SizedBox(height: 8),
            TextField(
              controller: _address,
              keyboardType: TextInputType.url,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: t.address,
                hintText: 'https://nitido-buzon.….workers.dev',
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _connect(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _isBusy ? null : _connect,
              child: Text(t.test),
            ),
          ]),
        ],
      ),
      TextButton(
        onPressed: _isBusy ? null : _deleteKeys,
        child: Text(t.delete_keys),
      ),
    ];
  }

  List<Widget> _connected(
    BuildContext context,
    MailboxState state,
    MailboxConfig config,
  ) {
    final translations = Translations.of(context);
    final t = translations.ai_mailbox;
    final colors = Theme.of(context).colorScheme;
    final lastAiUse = state.status?.lastAiUse;
    final collectedAt = state.collectedAt;

    return [
      // The notices bring their own space, and there may be none
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsSection(
            children: [
              ListTile(
                leading: Icon(
                  state.problem == null
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                ),
                title: Text(t.connected),
                subtitle: Text(config.address!),
              ),
              _inCard([
                if (state.status != null)
                  Text(
                    lastAiUse == null
                        ? t.no_ai_use
                        : t.last_ai_use(date: _date(lastAiUse)),
                  ),
                if (collectedAt != null)
                  Text(t.last_collect(date: _date(collectedAt))),
                if (state.problem case final problem?)
                  Text(
                    mailboxProblemText(translations, problem),
                    style: TextStyle(color: colors.error),
                  ),
              ]),
            ],
          ),
          const MailboxNotices(),
        ],
      ),
      FilledButton.tonalIcon(
        onPressed: _isBusy ? null : () => _run(_collect),
        icon: const Icon(Icons.sync),
        label: Text(t.collect_now),
      ),
      SettingsSection(
        title: t.sharing.title,
        children: [
          _inCard([
            if (config.sharedAccounts == null)
              Text(t.sharing.none)
            else
              FutureBuilder(
                future: _sharedOf(config),
                builder: (context, snapshot) => snapshot.data == null
                    ? const SizedBox.shrink()
                    : Text(
                        t.sharing.summary(
                          accounts: (snapshot.data!['cuentas'] as List).length,
                          categories:
                              (snapshot.data!['categorias'] as List).length,
                        ),
                      ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  RouteUtils.pushRoute(const AiSharePage.mailbox()),
              icon: const Icon(Icons.checklist),
              label: Text(t.sharing.choose),
            ),
          ]),
        ],
      ),
      SettingsSection(
        children: [
          ExpansionTile(
            // Keyed: what is before them comes and goes
            key: const ValueKey('claude'),
            shape: const Border(),
            // Until Claude uses the mailbox, this is what is left to do
            initiallyExpanded: state.status != null && lastAiUse == null,
            title: Text(t.claude.title),
            children: [
              _inCard([Text(t.claude.help)]),
              _value('URL', '${config.address}/mcp'),
              _value('API key', config.aiKey, secret: config.aiKey),
              _inCard([
                Text(t.claude.api_key_help),
                const SizedBox(height: 12),
                Text(t.claude.no_sign_in),
              ]),
              _value(
                'authorization',
                'Bearer ${config.aiKey}',
                secret: config.aiKey,
              ),
              _showKeysButton(),
              _inCard([
                Text(
                  t.claude.notes,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ]),
            ],
          ),
          ExpansionTile(
            key: const ValueKey('keys'),
            shape: const Border(),
            title: Text(t.keys_title),
            children: [
              _value('CLAVE_IA', config.aiKey, secret: config.aiKey),
              _value('CLAVE_APP', config.appKey, secret: config.appKey),
              _showKeysButton(),
            ],
          ),
        ],
      ),
      TextButton.icon(
        onPressed: _isBusy ? null : _disconnect,
        style: TextButton.styleFrom(foregroundColor: colors.error),
        icon: const Icon(Icons.link_off),
        label: Text(t.disconnect),
      ),
    ];
  }
}
