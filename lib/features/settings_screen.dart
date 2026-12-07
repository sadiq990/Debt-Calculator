import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../core/money.dart';
import '../data/backup_codec.dart';
import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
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

  @override
  void initState() {
    super.initState();
    _shop = TextEditingController(text: LedgerScope.read(context).shopName);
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

    Widget row(String title, String? subtitle, IconData icon, void Function(BuildContext) onTap, {Widget? trailing}) =>
        Builder(
          builder: (ctx) => CupertinoListTile(
            padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
            leading: Icon(icon, color: p.primary),
            title: Text(title, style: TextStyles.body(p)),
            subtitle: subtitle == null ? null : Text(subtitle, style: TextStyles.caption(p)),
            trailing: trailing ?? Icon(CupertinoIcons.chevron_forward, size: 16, color: p.muted),
            onTap: _busy ? null : () => onTap(ctx),
          ),
        );

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(l.settingsTitle)),
      child: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(vertical: Space.l),
              children: [
                CupertinoListSection.insetGrouped(
                  header: Text(l.shopSection),
                  backgroundColor: p.bg,
                  decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(Radii.card)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(Space.m),
                      child: LabeledField(
                        label: l.shopNameLabel,
                        child: CupertinoTextField(
                          controller: _shop,
                          placeholder: l.shopNamePlaceholder,
                          style: TextStyles.body(p),
                          textCapitalization: TextCapitalization.words,
                          padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 12),
                          decoration: BoxDecoration(
                              color: p.bg, borderRadius: BorderRadius.circular(Radii.field), border: Border.all(color: p.divider)),
                          onChanged: ledger.setShopName,
                        ),
                      ),
                    ),
                    row(l.currencyLabel, null, CupertinoIcons.money_dollar_circle, (_) => _pickCurrency(),
                        trailing: Text(ledger.currencyCode, style: TextStyles.headline(p).copyWith(color: p.muted))),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  header: Text(l.dataSection),
                  backgroundColor: p.bg,
                  decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(Radii.card)),
                  children: [
                    row(l.exportCsv, l.exportCsvHint, CupertinoIcons.table, _exportCsv),
                    row(l.backupJson, l.backupJsonHint, CupertinoIcons.cloud_upload, _backup),
                    row(l.restoreJson, l.restoreJsonHint, CupertinoIcons.arrow_counterclockwise, (_) => _restore()),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.xl),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(CupertinoIcons.lock_shield, size: 18, color: p.muted),
                      const SizedBox(width: Space.s),
                      Expanded(child: Text(l.privacyNote, style: TextStyles.caption(p))),
                    ],
                  ),
                ),
              ],
            ),
            if (_busy) const Center(child: CupertinoActivityIndicator(radius: 14)),
          ],
        ),
      ),
    );
  }
}
