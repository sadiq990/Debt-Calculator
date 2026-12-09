import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import '../platform/app_lock.dart';
import '../state/ledger_controller.dart';

/// Gives screens access to the device authenticator.
class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.authenticator, required super.child});
  final Authenticator authenticator;

  static Authenticator of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AuthScope>()!.authenticator;

  @override
  bool updateShouldNotify(AuthScope old) => old.authenticator != authenticator;
}

/// Covers the app with a lock screen when "Lock with Face ID" is on:
/// at launch and whenever the app comes back from the background.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  bool _unlocked = false;
  bool _prompting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Only `paused` (truly backgrounded) relocks; the Face ID sheet itself
  // only makes the app `inactive`, so it cannot cause a prompt loop.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _unlocked) setState(() => _unlocked = false);
    if (state == AppLifecycleState.resumed) _maybePrompt();
  }

  bool _needsLock(LedgerController ledger) =>
      ledger.status == LoadStatus.ready && ledger.appLock && !_unlocked;

  void _maybePrompt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _needsLock(LedgerScope.read(context))) _unlock();
    });
  }

  Future<void> _unlock() async {
    if (_prompting) return;
    _prompting = true;
    final ok = await AuthScope.of(context).authenticate(AppLocalizations.of(context).unlockReason);
    _prompting = false;
    if (ok && mounted) setState(() => _unlocked = true);
  }

  @override
  Widget build(BuildContext context) {
    final ledger = LedgerScope.of(context);
    final locked = _needsLock(ledger);
    if (locked) _maybePrompt();
    return Stack(
      children: [
        // Keep the app mounted but hidden and unreachable while locked.
        ExcludeSemantics(excluding: locked, child: Offstage(offstage: locked, child: widget.child)),
        if (locked) const _LockScreen(),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.of(context);
    return ColoredBox(
      color: p.bg,
      child: SafeArea(
        child: Center(
          child: StateMessage(
            icon: CupertinoIcons.lock_fill,
            title: l.lockedTitle,
            body: l.lockedBody,
            action: PillButton(
              label: l.unlock,
              icon: CupertinoIcons.lock_open_fill,
              expand: false,
              onPressed: () => context.findAncestorStateOfType<_LockGateState>()?._unlock(),
            ),
          ),
        ),
      ),
    );
  }
}
