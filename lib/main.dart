// Triggering hot reload for test
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:termux_flutter_ide/theme/app_theme.dart';
import 'package:termux_flutter_ide/editor/editor_page.dart';
import 'package:termux_flutter_ide/settings/settings_page.dart';
import 'package:termux_flutter_ide/settings/settings_providers.dart';
import 'package:termux_flutter_ide/core/snackbar_service.dart';

import 'package:termux_flutter_ide/setup/setup_wizard.dart';
import 'l10n/l10n.dart';

void main() {
  runApp(const ProviderScope(child: TermuxFlutterIDE()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const EditorPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/setup',
      builder: (context, state) => const SetupWizardPage(),
    ),
  ],
);

class TermuxFlutterIDE extends ConsumerStatefulWidget {
  const TermuxFlutterIDE({super.key});

  @override
  ConsumerState<TermuxFlutterIDE> createState() => _TermuxFlutterIDEState();
}

class _TermuxFlutterIDEState extends ConsumerState<TermuxFlutterIDE> {
  @override
  void initState() {
    super.initState();
    // Start SSH connection globally on app launch
    // Use Future.microtask or just unawaited async to ensure UI renders first
    // NO-OP: SSH removed, using TermuxBridge only.
  }

  // _initApp removed - using TermuxBridge exclusively

  @override
  Widget build(BuildContext context) {
    final messengerKey = ref.watch(scaffoldMessengerKeyProvider);
    final appThemeMode = ref.watch(appThemeProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedAppLocales,
      localeResolutionCallback: (locale, _) => resolveAppLocale(locale),
      theme: AppTheme.getThemeData(appThemeMode),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
    );
  }
}
