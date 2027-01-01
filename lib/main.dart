import 'dart:async';
import 'dart:ui';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/auth/app_lock_gate.dart';
import 'package:nitido/app/auth/startup_error_screen.dart';
import 'package:nitido/app/auth/welcome_screen.dart';
import 'package:nitido/app/home/dashboard_widgets/registry_bootstrap.dart';
import 'package:nitido/app/layout/page_switcher.dart';
import 'package:nitido/app/layout/widgets/app_navigation_sidebar.dart';
import 'package:nitido/app/layout/window_bar.dart';
import 'package:nitido/app/onboarding/onboarding.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_permissions.page.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/services/user-setting/utils/get_theme_from_string.dart';
import 'package:nitido/core/presentation/helpers/global_snackbar.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/routes/handle_will_pop_scope.dart';
import 'package:nitido/core/routes/root_navigator_observer.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/utils/app_utils.dart';
import 'package:nitido/core/utils/crash_reports.dart';
import 'package:nitido/core/utils/keyboard_intents.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/scroll_behavior_override.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/services/notifications/reminders_service.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/recurrent_transactions_page.dart';
import 'package:nitido/app/transactions/transactions.page.dart';
import 'package:nitido/core/services/rate_providers/rate_refresh_service.dart';
import 'package:nitido/core/services/statement_import/statement_batches_service.dart';

Future<void> main() async {
  // Android keeps these in a log that ends in the bug reports
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};

  unawaited(
    runZonedGuarded<Future<void>>(
      () async {
        WidgetsFlutterBinding.ensureInitialized();

        // Keep the native splash screen until there is something to show
        WidgetsBinding.instance.deferFirstFrame();

        // Before anything else, to know if the rest fails
        await _initializeErrorReports();

        await _startApp();
        WidgetsBinding.instance.allowFirstFrame();
      },
      // Hook 3: errores async dentro de la zona
      (error, stack) => Logger.recordError(error, stack, fatal: true),
    ),
  );
}

/// Always initialize Firebase — sync is always available.
/// If Firebase init fails (offline, misconfigured), the app works offline.
Future<void> _initializeErrorReports() async {
  try {
    await Firebase.initializeApp();

    // Hook 1: errores de Flutter framework
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      Logger.recordError(
        details.exception,
        details.stack,
        reason: details.context?.toDescription(),
        fatal: true,
      );
    };

    // Hook 2: errores async no capturados a nivel platform
    PlatformDispatcher.instance.onError = (error, stack) {
      Logger.recordError(error, stack, fatal: true);
      return true;
    };

    // Turns the reports off if the user did, and in debug
    await CrashReports.load();
  } catch (e) {
    debugPrint('Firebase initialization failed (app works offline): $e');
  }
}

/// Shows the app or, if it can not be started, a screen to try it again and to
/// export the data. It must never stay in the splash screen.
Future<void> _startApp() async {
  try {
    await _initializeApp();
    runApp(InitializeApp(key: appStateKey));
  } catch (e, stack) {
    Logger.recordError(e, stack, reason: 'The app could not start');

    try {
      await LocaleSettings.useDeviceLocale();
    } catch (e) {
      debugPrint('Error loading the locale: $e');
    }
    runApp(
      TranslationProvider(child: const StartupErrorApp(onRetry: _startApp)),
    );
  }
}

/// What the app needs before the first frame.
Future<void> _initializeApp() async {
  // Wire the KeyValueService refresh hook to the live root state. The base
  // service avoids importing main.dart (so unit tests for any subclass can
  // run without pulling the full app graph); we install the callback here
  // before the first setItem can fire from app startup code.
  onGlobalAppStateRefresh = () {
    appStateKey.currentState?.refreshAppState();
    unawaited(HiddenModeService.instance.reloadIfChanged());
    unawaited(AppLockService.instance.updateRecentsProtection());
  };

  // Before the database is used
  await BackupDatabaseService.recoverInterruptedRestore();

  // Initialize settings first so we can check the sync flag
  await UserSettingService.instance.initializeGlobalStateMap();
  await AppDataService.instance.initializeGlobalStateMap();

  // One-time migration: move pre-BYOK Nexus credentials into the new
  // per-provider store. Idempotent — subsequent runs no-op.
  unawaited(
    AiCredentialsStore.instance.migrateFromLegacyStore().catchError((e) {
      debugPrint('AiCredentialsStore.migrateFromLegacyStore error: $e');
      return false;
    }),
  );

  // Must complete BEFORE runApp: visibleAccountIdsStream seeds from the
  // locked state, and a late init lets the dashboard render with
  // `visibleIds == null` for the first frame — leaking saving accounts.
  await HiddenModeService.instance.init();

  // Populate the dashboard widget registry BEFORE runApp so the dashboard
  // renderer always observes a fully populated registry on its first frame
  // (see dashboard-widgets spec § DashboardWidgetRegistry).
  registerDashboardWidgets();

  unawaited(
    RateRefreshService.instance.refreshIfNeeded().catchError((e) {
      debugPrint('Error updating the exchange rates: $e');
    }),
  );

  if (kDebugMode) {
    // Debug-only housekeeping to keep attachment storage clean while iterating.
    unawaited(
      AttachmentsService.instance
          .purgeOrphans()
          .then((removed) {
            debugPrint('purgeOrphans removed $removed items');
          })
          .catchError((e) {
            debugPrint('purgeOrphans error: $e');
          }),
    );
  }

  unawaited(
    LocalNotificationService.instance.initialize().catchError((e) {
      debugPrint('Local notification init error: $e');
    }),
  );

  // The first screen goes before: this also uses the database
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future.delayed(const Duration(seconds: 2), () {
      unawaited(AutoImportController.instance.start());
      unawaited(AiMailbox.instance.start());
      RemindersService.instance.start();
    });
  });

  // Initial state: ON if the user asked us to start locked, OR if the user
  // left the runtime toggle ON in the previous session. This keeps the
  // toggle sticky across restarts (FIX: was only reading privateModeAtLaunch).
  unawaited(
    PrivateModeService.instance.setPrivateMode(
      appStateSettings[SettingKey.privateModeAtLaunch] == '1' ||
          appStateSettings[SettingKey.privateMode] == '1',
    ),
  );

  // --- Preload locale asynchronously BEFORE runApp ---
  // slang uses deferred imports for locale libs, so the *Sync variants fail
  // at runtime with "Deferred library l_xx was not loaded". Awaiting the
  // async version here still guarantees the locale is ready before the first
  // frame, avoiding the translation-stream pulse that caused extra rebuilds.
  try {
    final lang = appStateSettings[SettingKey.appLanguage];
    if (lang != null && lang.isNotEmpty) {
      final setLocale = await LocaleSettings.setLocaleRaw(lang);
      if (setLocale.languageTag != lang) {
        Logger.printDebug(
          'Warning: requested locale `$lang` unavailable. '
          'Fallback to `${setLocale.languageTag}`.',
        );
        // Clear the stored value so we fall back to device locale next launch.
        unawaited(
          UserSettingService.instance
              .setItem(SettingKey.appLanguage, null)
              .then((_) {}),
        );
      }
    } else {
      await LocaleSettings.useDeviceLocale();
    }
  } catch (e) {
    debugPrint('Error preloading locale: $e');
  }
  // -----------------------------------------
}

// ignore: library_private_types_in_public_api
GlobalKey<_InitializeAppState> appStateKey = GlobalKey();

class InitializeApp extends StatefulWidget {
  const InitializeApp({super.key});

  @override
  State<InitializeApp> createState() => _InitializeAppState();
}

class _InitializeAppState extends State<InitializeApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // HiddenModeService.init() is awaited in main() before runApp so the
    // lock state is authoritative by the first frame. Here we only hook the
    // lifecycle observer so the app re-locks when it goes to background.
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addObserver(HiddenModeService.instance);
    AppLockService.instance.lockIfEnabled();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WidgetsBinding.instance.removeObserver(HiddenModeService.instance);
    super.dispose();
  }

  /// While the app is locked, the back button must not close the screens that
  /// are behind. This is asked before than to the navigator.
  @override
  Future<bool> didPopRoute() async => AppLockService.instance.isLocked.value;

  void refreshAppState() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // ignore: prefer_const_constructors
    return NitidoAppEntryPoint(key: const ValueKey('App Entry Point'));
  }
}

class NitidoAppEntryPoint extends StatelessWidget {
  const NitidoAppEntryPoint({super.key});

  @override
  Widget build(BuildContext context) {
    Logger.printDebug('------------------ APP ENTRY POINT ------------------');

    // Locale is preloaded asynchronously in main() before runApp, so we do
    // NOT set it here — doing so pulses the translation stream and causes
    // extra rebuilds.

    return TranslationProvider(
      child: MaterialAppContainer(
        amoledMode: appStateSettings[SettingKey.amoledMode]! == '1',
        accentColor: appStateSettings[SettingKey.accentColor]!,
        darkBackground: appStateSettings[SettingKey.darkBackground],
        lightBackground: appStateSettings[SettingKey.lightBackground],
        themeMode: getThemeFromString(appStateSettings[SettingKey.themeMode]!),
      ),
    );
  }
}

class MaterialAppContainer extends StatelessWidget {
  const MaterialAppContainer({
    super.key,
    required this.themeMode,
    required this.accentColor,
    required this.amoledMode,
    this.darkBackground,
    this.lightBackground,
  });

  final ThemeMode themeMode;
  final String accentColor;
  final bool amoledMode;
  final String? darkBackground;
  final String? lightBackground;

  SystemUiOverlayStyle getSystemUiOverlayStyle(ThemeData theme) {
    if (theme.brightness == Brightness.light) {
      return SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        systemStatusBarContrastEnforced: false,
        statusBarIconBrightness: Brightness.dark,
        statusBarColor: kIsWeb ? Colors.black : Colors.transparent,
        systemNavigationBarColor: theme.scaffoldBackgroundColor,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      );
    } else {
      return SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
        statusBarIconBrightness: Brightness.light,
        statusBarColor: kIsWeb ? Colors.black : Colors.transparent,
        systemNavigationBarColor: theme.scaffoldBackgroundColor,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      );
    }
  }

  /// What goes over every page. The style of the system bars is declared and
  /// not set once: the app bar of a page would replace all of it, and Android
  /// keeps the old color of the navigation bar, with icons that may not be seen.
  Widget buildOverPages(BuildContext context, Widget? child) =>
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: getSystemUiOverlayStyle(Theme.of(context)),
        child: AppLockGate(child: child ?? const SizedBox.shrink()),
      );

  @override
  Widget build(BuildContext context) {
    // Get the language of the Intl in each rebuild of the TranslationProvider:
    Intl.defaultLocale = LocaleSettings.currentLocale.languageTag;

    final introSeen = appStateData[AppDataKey.introSeen] == '1';
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return MaterialApp(
          title: 'Nitido',
          debugShowCheckedModeBanner: false,
          color: Theme.of(context).colorScheme.primary,
          shortcuts: appShortcuts,
          actions: keyboardIntents,
          locale: TranslationProvider.of(context).flutterLocale,
          scrollBehavior: ScrollBehaviorOverride(),
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          scaffoldMessengerKey: snackbarKey,
          theme: getThemeData(
            context,
            isDark: false,
            amoledMode: amoledMode,
            lightDynamic: lightDynamic,
            darkDynamic: darkDynamic,
            accentColor: accentColor,
            darkBackground: darkBackground,
            lightBackground: lightBackground,
          ),
          darkTheme: getThemeData(
            context,
            isDark: true,
            amoledMode: amoledMode,
            lightDynamic: lightDynamic,
            darkDynamic: darkDynamic,
            accentColor: accentColor,
            darkBackground: darkBackground,
            lightBackground: lightBackground,
          ),
          themeMode: themeMode,
          // Instant theme swap (no cross-fade) — avoids thrashing animated
          // children (e.g. ExpandableFab) during the transition, which was
          // stalling the FAB fan after an accent color change.
          themeAnimationDuration: Duration.zero,
          navigatorKey: rootNavigatorKey,
          navigatorObservers: [MainLayoutNavObserver()],
          builder: buildOverPages,
          home: HandleWillPopScope(
            child: Builder(
              builder: (context) {
                final mainSide = Stack(
                  children: [
                    InitialPageRouteNavigator(introSeen: introSeen),
                    GlobalSnackbar(key: globalSnackbarKey),
                  ],
                );

                final mainContent = ColoredBox(
                  color: getWindowBackgroundColor(context),
                  child: Row(
                    children: [
                      if (introSeen)
                        AppNavigationSidebar(key: navigationSidebarKey),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            if (AppUtils.isDesktop &&
                                !AppUtils.isMobileLayout(context)) {
                              return ClipRRect(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                ),
                                child: mainSide,
                              );
                            }

                            return mainSide;
                          },
                        ),
                      ),
                    ],
                  ),
                );

                if (!AppUtils.isDesktop) {
                  return mainContent;
                }

                return Column(
                  children: [
                    WindowBar(key: windowBarKey),
                    Expanded(child: mainContent),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Handles onboarding and optional authentication.
///
/// Flow:
/// 1. If not onboarded → WelcomeScreen (first run)
/// 2. If onboarded but introSeen is false → OnboardingPage (currency/category setup)
/// 3. Otherwise → PageSwitcher (main app)
///
/// The synchronization with the cloud also starts here.
class InitialPageRouteNavigator extends StatefulWidget {
  const InitialPageRouteNavigator({super.key, required this.introSeen});

  final bool introSeen;

  @override
  State<InitialPageRouteNavigator> createState() =>
      _InitialPageRouteNavigatorState();
}

class _InitialPageRouteNavigatorState extends State<InitialPageRouteNavigator> {
  @override
  void initState() {
    super.initState();

    // After the first frame, so it does not delay it. It does nothing if there
    // is not a session.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseSyncService.instance.start();
    });

    // The automatic copies of the data, if they are on and one is due
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AutoBackupService.instance.start();
    });

    // Purge statement import batches older than 7 days on each session start.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      StatementBatchesService.instance.purge().catchError((e) {
        debugPrint('StatementBatchesService.purge error: $e');
      });
    });

    // Here and not in the notification: this only exists once the app is
    // unlocked, and the app may not have been open.
    _pendingTapped.addListener(_openPendingImports);
    _tappedPayments.addListener(_openPayments);
    _autoImport.addListener(_warnIfNotListening);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openPendingImports();
      _openPayments();
      _warnIfNotListening();
    });
  }

  final _autoImport = AutoImportController.instance.state;

  /// Android needs a moment to connect the listener. Some phones never do it.
  static const _connectionTime = Duration(seconds: 30);
  Timer? _connectionTimer;

  /// Without the permission, or if Android does not run the listener, the user
  /// would think that the movements are being read. The first one happens after
  /// updating: the listener is another one for Android.
  void _warnIfNotListening() {
    if (_autoImport.value.listener == ListenerState.disconnected) {
      _connectionTimer ??= Timer(
        _connectionTime,
        () => _warnAbout(
          ListenerState.disconnected,
          t.settings.auto_import.listener.disconnected,
        ),
      );
      return;
    }
    _connectionTimer?.cancel();
    _connectionTimer = null;

    _warnAbout(
      ListenerState.noPermission,
      t.settings.auto_import.listener.no_permission,
    );
  }

  /// Only once each time that the app is opened.
  void _warnAbout(ListenerState problem, String message) {
    if (!mounted ||
        _autoImport.value.listener != problem ||
        !widget.introSeen ||
        appStateData[AppDataKey.onboarded] != '1') {
      return;
    }
    _autoImport.removeListener(_warnIfNotListening);

    NitidoSnackbar.warning(
      SnackbarParams(
        message,
        duration: const Duration(seconds: 10),
        actions: [
          NitidoSnackbarAction(
            label: t.settings.auto_import.listener.enable,
            onPressed: () =>
                RouteUtils.pushRoute(const CapturePermissionsPage()),
          ),
        ],
      ),
    );
  }

  final _pendingTapped = LocalNotificationService.instance.isPendingTapped;

  void _openPendingImports() {
    if (!mounted ||
        !_pendingTapped.value ||
        !widget.introSeen ||
        appStateData[AppDataKey.onboarded] != '1') {
      return;
    }
    _pendingTapped.value = false;
    RouteUtils.pushRoute(const PendingImportsPage());
  }

  final _tappedPayments = LocalNotificationService.instance.tappedPayments;

  void _openPayments() {
    final payload = _tappedPayments.value;
    if (!mounted ||
        payload == null ||
        !widget.introSeen ||
        appStateData[AppDataKey.onboarded] != '1') {
      return;
    }
    _tappedPayments.value = null;
    RouteUtils.pushRoute(
      payload == LocalNotificationService.recurringPaymentsPayload
          ? const RecurrentTransactionPage()
          : const TransactionsPage(),
    );
  }

  @override
  void dispose() {
    _pendingTapped.removeListener(_openPendingImports);
    _tappedPayments.removeListener(_openPayments);
    _autoImport.removeListener(_warnIfNotListening);
    _connectionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarded = appStateData[AppDataKey.onboarded] == '1';

    Logger.printDebug(
      'ROUTE STATE: onboarded=$onboarded, introSeen=${widget.introSeen}, '
      'syncAvailable=${FirebaseSyncService.instance.isFirebaseAvailable}',
    );

    // First run: show welcome screen
    if (!onboarded) {
      return HeroControllerScope(
        controller: MaterialApp.createMaterialHeroController(),
        child: Navigator(
          key: navigatorKey,
          onGenerateRoute: (settings) =>
              RouteUtils.getPageRouteBuilder(const WelcomeScreen()),
        ),
      );
    }

    return HeroControllerScope(
      controller: MaterialApp.createMaterialHeroController(),
      child: Navigator(
        key: navigatorKey,
        onGenerateRoute: (settings) => RouteUtils.getPageRouteBuilder(
          widget.introSeen
              ? PageSwitcher(key: tabsPageKey)
              : const OnboardingPage(),
        ),
      ),
    );
  }
}
