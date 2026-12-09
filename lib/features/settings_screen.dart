import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../core/money.dart';
import '../data/backup_codec.dart';
import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
import 'lock_gate.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/ledger_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _shop;
  bool _busy = false;
  bool _authAvailable = false;

  @override
  void initState() {
    super.initState();
    _shop = TextEditingController(text: LedgerScope.read(context).shopName);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await AuthScope.of(context).isAvailable();
      if (mounted) setState(() => _authAvailable = ok);
    });
  }

  /// Turning the lock on or off always needs Face ID / passcode first.
  Future<void> _toggleLock(bool on) async {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.read(context);
    final ok = await AuthScope.of(context).authenticate(l.unlockReason);
    if (ok) await ledger.setAppLock(on);
  }

  @override
  void dispose() {
    _shop.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() op) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await op();
    } catch (e) {
      debugPrint('settings op failed: $e');
      if (mounted) await showMessage(context, l.errorBody, ok: l.ok);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Rect? _origin(BuildContext ctx) {
    final box = ctx.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  String get _stamp => DateFormat('yyyy-MM-dd').format(LedgerScope.read(context).now);

  Future<void> _exportCsv(BuildContext ctx) => _guard(() async {
        final l = AppLocalizations.of(context);
        final ledger = LedgerScope.read(context);
        final csv = encodeCsv(ledger.snapshot,
            header: l.csvHeader, creditLabel: l.csvCredit, paymentLabel: l.csvPayment, currencyDigits: ledger.digits);
        // UTF-8 BOM so Excel shows non-Latin names correctly.
        final bytes = utf8.encode('﻿$csv');
        await SharePlus.instance.share(ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'text/csv')],
          fileNameOverrides: ['borrow-$_stamp.csv'],
          sharePositionOrigin: _origin(ctx),
        ));
      });

  Future<void> _backup(BuildContext ctx) => _guard(() async {
        final json = encodeBackup(LedgerScope.read(context).snapshot);
        await SharePlus.instance.share(ShareParams(
          files: [XFile.fromData(utf8.encode(json), mimeType: 'application/json')],
          fileNameOverrides: ['borrow-backup-$_stamp.json'],
          sharePositionOrigin: _origin(ctx),
        ));
      });

  Future<void> _restore() => _guard(() async {
        final l = AppLocalizations.of(context);
        final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
        if (files.isEmpty || !mounted) return;
        final source = await files.first.xFile.readAsString();
        final snapshot = () {
          try {
            return decodeBackup(source);
          } on BackupFormatException {
            return null;
          }
        }();
        if (!mounted) return;
        if (snapshot == null) return showMessage(context, l.restoreInvalid, ok: l.ok);
        final ok = await confirmDestructive(context,
            title: l.restoreConfirmTitle, body: l.restoreConfirmBody, confirm: l.restore, cancel: l.cancel);
        if (!ok || !mounted) return;
        await LedgerScope.read(context).restore(snapshot);
        if (!mounted) return;
        _shop.text = LedgerScope.read(context).shopName;
        if (mounted) await showMessage(context, l.restoreDone(snapshot.customers.length), ok: l.ok);
      });

  Future<void> _pickCurrency() async {
    final ledger = LedgerScope.read(context);
    final codes = {ledger.currencyCode, ...commonCurrencies}.toList();
    var index = codes.indexOf(ledger.currencyCode);
    final p = Palette.of(context);
    final l = AppLocalizations.of(context);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 300,
        color: p.surface,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(alignment: Alignment.centerRight, child: CupertinoButton(onPressed: () => Navigator.pop(ctx), child: Text(l.done))),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(initialItem: index),
                  onSelectedItemChanged: (i) => index = i,
                  children: [
                    for (final c in codes)
                      Center(child: Text('$c  ${NumberFormat.simpleCurrency(name: c).currencySymbol}', style: TextStyles.body(p))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (codes[index] != ledger.currencyCode) await ledger.setCurrency(codes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);

    Widget row(String title, String? subtitle, IconData icon, Color tint, void Function(BuildContext) onTap, {Widget? trailing}) =>
        Builder(
          builder: (ctx) => Pressable(
            haptic: false,
            semanticLabel: title,
            onPressed: _busy ? null : () => onTap(ctx),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: ShapeDecoration(color: tint, shape: squircle(10)),
                      child: Icon(icon, size: 17, color: const Color(0xFFFFFFFF)),
                    ),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyles.headline(p).copyWith(fontWeight: FontWeight.w500)),
                          if (subtitle != null) Text(subtitle, style: TextStyles.caption(p)),
                        ],
                      ),
                    ),
                    trailing ?? Icon(CupertinoIcons.chevron_forward, size: 14, color: p.muted.withValues(alpha: 0.6)),
                  ],
                ),
              ),
            ),
          ),
        );

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(l.settingsTitle),
        leading: BackToHome(label: l.back, onHome: () => context.go('/')),
        border: null,
        backgroundColor: p.bg,
      ),
      child: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, Space.xxxl),
            children: [
              SectionHeader(l.shopSection),
              Surface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(Space.l),
                      child: LabeledField(
                        label: l.shopNameLabel,
                        child: AppTextField(
                          controller: _shop,
                          placeholder: l.shopNamePlaceholder,
                          textCapitalization: TextCapitalization.words,
                          prefix: CupertinoIcons.bag,
                          onChanged: ledger.setShopName,
                        ),
                      ),
                    ),
                    Container(height: 0.5, color: p.divider, margin: const EdgeInsets.only(left: 62)),
                    row(l.currencyLabel, null, CupertinoIcons.money_dollar, const Color(0xFF1C8A5A), (_) => _pickCurrency(),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: ShapeDecoration(color: p.fill, shape: const StadiumBorder()),
                          child: Text(ledger.currencyCode, style: TextStyles.headline(p).copyWith(fontSize: 14)),
                        )),
                  ],
                ),
              ),
              if (_authAvailable) ...[
                SectionHeader(l.securitySection),
                GroupedList(
                  children: [
                    row(l.faceIdLock, l.faceIdLockHint, CupertinoIcons.lock_shield_fill, const Color(0xFF0B0C0E), (_) => _toggleLock(!ledger.appLock),
                        trailing: CupertinoSwitch(value: ledger.appLock, onChanged: _busy ? null : _toggleLock)),
                  ],
                ),
              ],
              SectionHeader(l.dataSection),
              GroupedList(
                inset: 62,
                children: [
                  row(l.exportCsv, l.exportCsvHint, CupertinoIcons.table, const Color(0xFF2F6FEB), _exportCsv),
                  row(l.backupJson, l.backupJsonHint, CupertinoIcons.tray_arrow_up_fill, const Color(0xFF6B5BD6), _backup),
                  row(l.restoreJson, l.restoreJsonHint, CupertinoIcons.arrow_counterclockwise, const Color(0xFFE07A1F), (_) => _restore()),
                ],
              ),
              const SizedBox(height: Space.xl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: Space.xs, top: 1),
                    child: Icon(CupertinoIcons.lock_shield_fill, size: 16, color: p.muted),
                  ),
                  const SizedBox(width: Space.s),
                  Expanded(child: Text(l.privacyNote, style: TextStyles.caption(p))),
                ],
              ),
            ],
          ),
          if (_busy) const Center(child: CupertinoActivityIndicator(radius: 14)),
        ],
      ),
    );
  }
}
