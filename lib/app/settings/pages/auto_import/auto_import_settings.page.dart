import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/settings/pages/ai/ai_settings.page.dart';
import 'package:nitido/app/settings/pages/auto_import/binance_api_config.page.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_diagnostics.page.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_permissions.page.dart';
import 'package:nitido/app/settings/pages/auto_import/widgets/listener_status_card.dart';
import 'package:nitido/app/settings/widgets/settings_section.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/services/auto_import/supported_banks.dart';
import 'package:nitido/core/services/bank_detection/bank_detection_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Settings page for the auto-import feature.
///
/// Allows the user to toggle the master switch, individual channels,
/// bank profiles, and access diagnostic information.
class AutoImportSettingsPage extends StatefulWidget {
  const AutoImportSettingsPage({super.key});

  @override
  State<AutoImportSettingsPage> createState() => _AutoImportSettingsPageState();
}

class _AutoImportSettingsPageState extends State<AutoImportSettingsPage> {
  late bool _autoImportEnabled;
  late bool _smsEnabled;
  late bool _notifEnabled;
  late bool _binanceApiEnabled;
  late bool _bdvSmsProfileEnabled;
  late bool _bdvNotifProfileEnabled;
  late bool _binanceApiProfileEnabled;

  late bool _aiParserEnabled;

  bool _hasBinanceCreds = false;

  /// The ones without a parser that are installed, or that the user has chosen.
  List<SupportedBank> _aiBanks = const [];

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _checkBinance();
    _loadAiBanks();
  }

  Future<void> _loadAiBanks() async {
    final ids = {
      ...await BankDetectionService().getInstalledBankIds(),
      ...UserSettingService.instance.aiParsedBanks,
    };
    if (!mounted) return;
    setState(() {
      _aiBanks = kSupportedBanks
          .where((b) => !b.hasDedicatedParser && ids.contains(b.profileId))
          .toList();
    });
  }

  void _loadSettings() {
    _autoImportEnabled = appStateSettings[SettingKey.autoImportEnabled] == '1';
    _smsEnabled = appStateSettings[SettingKey.smsImportEnabled] == '1';
    _notifEnabled = appStateSettings[SettingKey.notifListenerEnabled] == '1';
    _binanceApiEnabled = appStateSettings[SettingKey.binanceApiEnabled] == '1';
    _aiParserEnabled =
        appStateSettings[SettingKey.genericLlmParserEnabled] == '1';
    _bdvSmsProfileEnabled =
        appStateSettings[SettingKey.bdvSmsProfileEnabled] != '0';
    _bdvNotifProfileEnabled =
        appStateSettings[SettingKey.bdvNotifProfileEnabled] != '0';
    // MIGRATION: this toggle used to live under SettingKey.binanceNotifProfileEnabled.
    // That key was a misnomer — the profile is Binance API, not Binance notifications.
    // We now read/write to `binanceApiProfileEnabled`. Users who had disabled the old
    // key will have their Binance API profile re-enabled by default; they can flip it
    // off again manually here. No automatic data migration is performed.
    _binanceApiProfileEnabled =
        appStateSettings[SettingKey.binanceApiProfileEnabled] != '0';
  }

  Future<void> _checkBinance() async {
    try {
      _hasBinanceCreds = await BinanceCredentialsStore.instance
          .hasCredentials();
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _saveSetting(SettingKey key, bool value) async {
    await AutoImportController.instance.setSetting(key, value);
    if (mounted) setState(_loadSettings);
  }

  @override
  Widget build(BuildContext context) {
    final isAndroid = NativeCapture.isSupported;
    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final theme = Theme.of(context);
    final t = Translations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.settings.auto_import.menu_title)),
      body: SettingsPageBody(
        children: [
          // iOS banner
          if (isIOS)
            const InlineInfoCard(
              mode: InlineInfoCardMode.info,
              text:
                  'SMS y notificaciones push solo funcionan en Android. '
                  'Binance API funciona en todas las plataformas.',
            ),

          // Master toggle
          SettingsSection(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  'Captura automatica de movimientos bancarios '
                  'desde SMS, notificaciones y APIs.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SwitchListTile(
                secondary: Icon(
                  Icons.auto_mode,
                  color: _autoImportEnabled ? theme.colorScheme.primary : null,
                ),
                title: const Text('Auto-import activo'),
                subtitle: Text(
                  _autoImportEnabled ? 'Capturando movimientos' : 'Desactivado',
                ),
                value: _autoImportEnabled,
                onChanged: (v) => _saveSetting(SettingKey.autoImportEnabled, v),
              ),
            ],
          ),

          // Channels section — only visible when master toggle is ON
          if (_autoImportEnabled) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isAndroid)
                  const ListenerStatusCard(margin: EdgeInsets.only(bottom: 12)),
                SettingsSection(
                  title: 'Canales de captura',
                  children: [
                    if (isAndroid) ...[
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text('Notificaciones push'),
                        value: _notifEnabled,
                        onChanged: (v) =>
                            _saveSetting(SettingKey.notifListenerEnabled, v),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.sms_outlined),
                        title: Text(t.settings.auto_import.sms),
                        subtitle: Text(t.settings.auto_import.sms_descr),
                        value: _smsEnabled,
                        onChanged: (v) =>
                            _saveSetting(SettingKey.smsImportEnabled, v),
                      ),
                    ],

                    // Binance API (all platforms)
                    SwitchListTile(
                      secondary: Icon(Icons.sync, color: _binanceStatusColor()),
                      title: const Text('Binance API'),
                      subtitle: Text(_binanceStatusText()),
                      value: _binanceApiEnabled,
                      onChanged: (v) =>
                          _saveSetting(SettingKey.binanceApiEnabled, v),
                    ),
                    if (_binanceApiEnabled)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 52,
                          right: 16,
                          bottom: 8,
                        ),
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.key, size: 18),
                          label: Text(
                            _hasBinanceCreds
                                ? 'Configurar credenciales'
                                : 'Agregar credenciales',
                          ),
                          onPressed: () async {
                            final store = BinanceCredentialsStore.instance;
                            final old = await store.load();
                            await RouteUtils.pushRoute(
                              const BinanceApiConfigPage(),
                            );
                            await _checkBinance();
                            await AutoImportController.instance.refresh(
                              isNewBinanceKey: await store.load() != old,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // Bank profiles section
            SettingsSection(
              title: 'Perfiles de banco',
              children: [
                if (isAndroid) ...[
                  SwitchListTile(
                    title: const Text('BDV (SMS)'),
                    subtitle: const Text('Banco de Venezuela via SMS'),
                    value: _bdvSmsProfileEnabled,
                    onChanged: (v) =>
                        _saveSetting(SettingKey.bdvSmsProfileEnabled, v),
                  ),
                  SwitchListTile(
                    title: const Text('BDV (Notificaciones)'),
                    subtitle: const Text(
                      'Banco de Venezuela via notificaciones',
                    ),
                    value: _bdvNotifProfileEnabled,
                    onChanged: (v) =>
                        _saveSetting(SettingKey.bdvNotifProfileEnabled, v),
                  ),
                ],
                SwitchListTile(
                  title: const Text('Binance (API)'),
                  subtitle: const Text('Binance via API REST'),
                  value: _binanceApiProfileEnabled,
                  onChanged: (v) =>
                      _saveSetting(SettingKey.binanceApiProfileEnabled, v),
                ),
                if (isAndroid) ..._aiSection(t),
              ],
            ),

            // Pending imports link
            SettingsSection(
              title: 'Bandeja de movimientos',
              children: [
                StreamBuilder<int>(
                  stream: PendingImportService.instance.watchPendingCount(),
                  builder: (context, snapshot) {
                    final count = snapshot.data;
                    return ListTile(
                      leading: const Icon(Icons.inbox),
                      title: const Text('Ver bandeja de movimientos'),
                      subtitle: Text('${count ?? '…'} pendiente(s)'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          RouteUtils.pushRoute(const PendingImportsPage()),
                    );
                  },
                ),
              ],
            ),

            SettingsSection(
              children: [
                // Diagnostics section
                ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: const Text('Diagnostico'),
                  leading: const Icon(Icons.bug_report_outlined),
                  children: [
                    ListTile(
                      title: const Text('Forzar sincronizacion ahora'),
                      leading: const Icon(Icons.refresh),
                      onTap: () async {
                        try {
                          final result = await CaptureOrchestrator.instance
                              .pollNow();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  !result.isActive
                                      ? 'Binance no esta activado'
                                      : result.error != null
                                      ? 'No se pudo consultar Binance'
                                      : 'Sincronizacion completada '
                                            '(${result.added} nuevos)',
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                      },
                    ),
                    ListTile(
                      title: const Text('Ver historial de capturas'),
                      leading: const Icon(Icons.history),
                      subtitle: const Text(
                        'Diagnostico detallado de cada notificacion/SMS',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          RouteUtils.pushRoute(const CaptureDiagnosticsPage()),
                    ),
                  ],
                ),

                // Permissions checklist entry, with the extra steps of each OEM.
                if (isAndroid)
                  ListTile(
                    leading: Icon(
                      Icons.shield_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: const Text('Permisos del listener'),
                    subtitle: const Text(
                      'Acceso a notificaciones, y pasos extra de Xiaomi y otros',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        RouteUtils.pushRoute(const CapturePermissionsPage()),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _aiSection(Translations t) {
    final texts = t.settings.auto_import.ai;
    final isAiOn = appStateSettings[SettingKey.nexusAiEnabled] == '1';
    final chosen = UserSettingService.instance.aiParsedBanks;

    return [
      SwitchListTile(
        title: Text(texts.title),
        subtitle: Text(texts.descr),
        value: _aiParserEnabled,
        onChanged: (v) => _saveSetting(SettingKey.genericLlmParserEnabled, v),
      ),
      if (_aiParserEnabled && !isAiOn)
        ListTile(
          leading: const Icon(Icons.warning_amber_outlined),
          title: Text(texts.needs_ai),
          subtitle: Text(texts.needs_ai_descr),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await RouteUtils.pushRoute(const AiSettingsPage());
            await AutoImportController.instance.refresh();
            if (mounted) setState(() {});
          },
        ),
      if (_aiParserEnabled && _aiBanks.isEmpty)
        ListTile(enabled: false, title: Text(texts.no_banks)),
      if (_aiParserEnabled)
        for (final bank in _aiBanks)
          CheckboxListTile(
            title: Text(bank.displayName),
            subtitle: isAiOn ? null : Text(texts.badge),
            value: chosen.contains(bank.profileId),
            onChanged: (v) async {
              await UserSettingService.instance.setAiParsedBank(
                bank.profileId,
                v ?? false,
              );
              await AutoImportController.instance.refresh();
              if (mounted) setState(() {});
            },
          ),
    ];
  }

  // Binance status helpers
  String _binanceStatusText() {
    if (!_binanceApiEnabled) return 'Desactivado';
    if (!_hasBinanceCreds) return 'Sin credenciales';
    return t.settings.auto_import.binance_descr;
  }

  Color _binanceStatusColor() {
    if (!_binanceApiEnabled) return Colors.grey;
    if (!_hasBinanceCreds) return Colors.orange;
    return Colors.green;
  }
}
