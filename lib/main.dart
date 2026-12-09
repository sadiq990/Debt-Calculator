import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/backend.dart';
import 'data/database.dart';
import 'data/drift_backend.dart';
import 'data/memory_backend.dart';
import 'platform/app_lock.dart';
import 'platform/notifications.dart';
import 'demo/demo_seed.dart';
import 'state/ledger_controller.dart';

/// --dart-define=DEMO_MODE=true seeds screenshot data (in memory, never on disk).
/// --dart-define=DEMO_ROUTE=/customer/1 opens a screen directly.
const demoMode = bool.fromEnvironment('DEMO_MODE');
const demoRoute = String.fromEnvironment('DEMO_ROUTE', defaultValue: '/');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Inter', 'BricolageGrotesque']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
  });
  final LedgerBackend backend = demoMode
      ? MemoryBackend(demoSnapshot(DateTime.now()))
      // Web build is a design preview only; iOS uses SQLite.
      : kIsWeb
          ? MemoryBackend()
          : DriftBackend(AppDatabase(driftDatabase(name: 'borrow')));
  final controller = LedgerController(
    backend,
    notifications: kIsWeb ? const NoopNotifications() : LocalNotifications(),
  )..load();
  runApp(BorrowApp(
    controller: controller,
    initialLocation: demoMode ? demoRoute : '/',
    authenticator: kIsWeb ? const NoAuthenticator() : DeviceAuthenticator(),
  ));
}
