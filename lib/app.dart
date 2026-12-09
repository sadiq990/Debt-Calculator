import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';

import 'design_system/theme.dart';
import 'domain/models.dart';
import 'features/customer_detail_screen.dart';
import 'features/customer_form_screen.dart';
import 'features/entry_form_screen.dart';
import 'features/home_screen.dart';
import 'features/lock_gate.dart';
import 'features/settings_screen.dart';
import 'l10n/gen/app_localizations.dart';
import 'platform/app_lock.dart';
import 'state/ledger_controller.dart';

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(
          path: '/customer/new',
          pageBuilder: (_, _) => const CupertinoPage(fullscreenDialog: true, child: CustomerFormScreen()),
        ),
        GoRoute(
          path: '/customer/:id',
          builder: (_, s) => CustomerDetailScreen(customerId: int.parse(s.pathParameters['id']!)),
          routes: [
            GoRoute(
              path: 'edit',
              pageBuilder: (_, s) => CupertinoPage(
                fullscreenDialog: true,
                child: CustomerFormScreen(customerId: int.parse(s.pathParameters['id']!)),
              ),
            ),
            GoRoute(
              path: 'entry/new',
              pageBuilder: (_, s) => CupertinoPage(
                fullscreenDialog: true,
                child: EntryFormScreen(
                  customerId: int.parse(s.pathParameters['id']!),
                  type: s.uri.queryParameters['type'] == 'payment' ? EntryType.payment : EntryType.credit,
                ),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/entry/:id/edit',
          pageBuilder: (_, s) => CupertinoPage(
            fullscreenDialog: true,
            child: EntryFormScreen(entryId: int.parse(s.pathParameters['id']!)),
          ),
        ),
      ],
    );

class BorrowApp extends StatefulWidget {
  const BorrowApp({
    super.key,
    required this.controller,
    this.initialLocation = '/',
    this.authenticator = const NoAuthenticator(),
  });

  final LedgerController controller;
  final Authenticator authenticator;
  final String initialLocation;

  @override
  State<BorrowApp> createState() => _BorrowAppState();
}

class _BorrowAppState extends State<BorrowApp> {
  late final _router = buildRouter(initialLocation: widget.initialLocation);

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    return LedgerScope(
      controller: widget.controller,
      child: CupertinoApp.router(
        routerConfig: _router,
        builder: (context, child) => AuthScope(
          authenticator: widget.authenticator,
          child: LockGate(child: child!),
        ),
        onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
        theme: buildTheme(brightness),
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}
