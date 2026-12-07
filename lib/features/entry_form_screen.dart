import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
import '../domain/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/ledger_controller.dart';

/// Fast entry: big amount + on-screen keypad. New (customerId+type) or edit (entryId).
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, this.customerId, this.type, this.entryId})
      : assert(entryId != null || (customerId != null && type != null));

  final int? customerId;
  final EntryType? type;
  final int? entryId;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _note = TextEditingController();
  String _amount = '';
  late EntryType _type;
  late DateTime _date;
  Entry? _editing;
  bool _loaded = false, _saving = false, _showError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final ledger = LedgerScope.read(context);
    _editing = widget.entryId == null ? null : ledger.entry(widget.entryId!);
    final e = _editing;
    _type = e?.type ?? widget.type ?? EntryType.credit;
    final now = ledger.now;
    _date = e?.date ?? DateTime(now.year, now.month, now.day);
    _note.text = e?.note ?? '';
    if (e != null) {
      final d = ledger.digits;
      final major = e.amountMinor ~/ _pow(d), minor = e.amountMinor % _pow(d);
      _amount = d == 0 ? '$major' : (minor == 0 ? '$major' : '$major.${minor.toString().padLeft(d, '0')}');
    }
  }

  static int _pow(int d) => d == 0 ? 1 : 10 * _pow(d - 1);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _key(String k) {
    final digits = LedgerScope.read(context).digits;
    setState(() {
      _showError = false;
      if (k == '⌫') {
        if (_amount.isNotEmpty) _amount = _amount.substring(0, _amount.length - 1);
        return;
      }
      if (k == '.') {
        if (digits == 0 || _amount.contains('.')) return;
        _amount = _amount.isEmpty ? '0.' : '$_amount.';
        return;
      }
      final dot = _amount.indexOf('.');
      if (dot >= 0 && _amount.length - dot - 1 >= digits) return;
      if (_amount.replaceAll('.', '').length >= 10) return;
      _amount = _amount == '0' ? k : '$_amount$k';
    });
    HapticFeedback.selectionClick();
  }

  Future<void> _pickDate() async {
    final l = AppLocalizations.of(context);
    final p = Palette.of(context);
    var picked = _date;
    final now = LedgerScope.read(context).now;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 320,
        color: p.surface,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(onPressed: () => Navigator.pop(ctx), child: Text(l.done)),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _date,
                  maximumDate: DateTime(now.year, now.month, now.day, 23, 59),
                  onDateTimeChanged: (d) => picked = DateTime(d.year, d.month, d.day),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    setState(() => _date = picked);
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.read(context);
    final minor = parseMinor(_amount, ledger.digits);
    if (minor == null) {
      setState(() => _showError = true);
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _saving = true);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    try {
      final e = _editing;
      if (e == null) {
        await ledger.addEntry(customerId: widget.customerId!, type: _type, amountMinor: minor, date: _date, note: note);
      } else {
        await ledger.updateEntry(Entry(
            id: e.id, customerId: e.customerId, type: _type, amountMinor: minor, date: _date, note: note, createdAt: e.createdAt));
      }
      HapticFeedback.lightImpact();
      if (mounted) context.pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        await showMessage(context, l.errorBody, ok: l.ok);
      }
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDestructive(context,
        title: l.deleteEntryTitle, body: l.deleteEntryBody, confirm: l.delete, cancel: l.cancel);
    if (!ok || !mounted) return;
    await LedgerScope.read(context).deleteEntry(_editing!.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);
    final credit = _type == EntryType.credit;
    final color = credit ? p.owes : p.settled;
    final customer = ledger.customer(_editing?.customerId ?? widget.customerId!);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = ledger.now;
    final isToday = _date.year == now.year && _date.month == now.month && _date.day == now.day;
    final symbol = NumberFormat.simpleCurrency(name: ledger.currencyCode).currencySymbol;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        border: null,
        backgroundColor: p.bg,
        middle: Text(_editing != null ? l.editEntry : (customer?.name ?? ''), overflow: TextOverflow.ellipsis),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: () => context.pop(),
          child: Text(l.cancel),
        ),
        trailing: _editing == null
            ? null
            : CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                onPressed: _delete,
                child: Icon(CupertinoIcons.trash, color: p.owes, semanticLabel: l.delete),
              ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 0),
              child: _TypeToggle(
                value: _type,
                creditLabel: l.gaveCreditLabel,
                paymentLabel: l.gotPaymentLabel,
                onChanged: (t) => setState(() => _type = t),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: Space.l),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        liveRegion: true,
                        label: '${l.amountLabel}: ${_amount.isEmpty ? '0' : _amount} $symbol',
                        excludeSemantics: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: Motion.of(context, Motion.standard),
                            style: TextStyles.hero(_amount.isEmpty ? p.muted.withValues(alpha: 0.5) : color).copyWith(fontSize: 64),
                            child: Text('${credit ? '+' : '−'}$symbol${_amount.isEmpty ? '0' : _amount}'),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 28,
                        child: _showError
                            ? Center(child: Text(l.amountRequired, style: TextStyles.caption(p).copyWith(color: p.owes)))
                            : null,
                      ),
                      Pressable(
                        onPressed: _pickDate,
                        semanticLabel: '${l.dateLabel}: ${isToday ? l.today : DateFormat.yMMMd(locale).format(_date)}',
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: Space.l),
                          decoration: ShapeDecoration(color: p.fill, shape: const StadiumBorder()),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.calendar, size: 16, color: p.text),
                              const SizedBox(width: Space.s),
                              Text(isToday ? l.today : DateFormat.yMMMd(locale).format(_date),
                                  style: TextStyles.headline(p).copyWith(fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.l),
                      AppTextField(controller: _note, placeholder: l.notePlaceholder, prefix: CupertinoIcons.text_bubble),
                    ],
                  ),
                ),
              ),
            ),
            _Keypad(onKey: _key, decimals: ledger.digits > 0, deleteLabel: l.delete),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.m),
              child: PillButton(
                label: l.save,
                tone: credit ? ButtonTone.owes : ButtonTone.settled,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two-option capsule toggle with a sliding thumb.
class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.value, required this.creditLabel, required this.paymentLabel, required this.onChanged});
  final EntryType value;
  final String creditLabel, paymentLabel;
  final ValueChanged<EntryType> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final credit = value == EntryType.credit;
    Widget option(EntryType t, String label, IconData icon) {
      final selected = value == t;
      final color = t == EntryType.credit ? p.owes : p.settled;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (!selected) HapticFeedback.selectionClick();
              onChanged(t);
            },
            child: ExcludeSemantics(
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 15, color: selected ? color : p.muted),
                    const SizedBox(width: 6),
                    Text(label, style: TextStyles.headline(p).copyWith(fontSize: 15, color: selected ? p.text : p.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(color: p.fill, shape: const StadiumBorder()),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: Motion.of(context, Motion.standard),
            curve: Motion.curve,
            alignment: credit ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                height: 44,
                decoration: ShapeDecoration(
                  color: p.surface,
                  shape: const StadiumBorder(),
                  shadows: p.dark ? null : const [BoxShadow(color: Color(0x140B0C0E), blurRadius: 8, offset: Offset(0, 2))],
                ),
              ),
            ),
          ),
          Row(
            children: [
              option(EntryType.credit, creditLabel, CupertinoIcons.arrow_up_right),
              option(EntryType.payment, paymentLabel, CupertinoIcons.arrow_down_left),
            ],
          ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey, required this.decimals, required this.deleteLabel});
  final ValueChanged<String> onKey;
  final bool decimals;
  final String deleteLabel;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final sep = NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag()).symbols.DECIMAL_SEP;
    const rows = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['.', '0', '⌫']];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Column(
        children: [
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.s),
              child: Row(
                children: [
                  for (var i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: Space.s),
                    Expanded(
                      child: row[i] == '.' && !decimals
                          ? const SizedBox(height: 54)
                          : Pressable(
                              haptic: false,
                              semanticLabel: row[i] == '⌫' ? deleteLabel : (row[i] == '.' ? sep : row[i]),
                              onPressed: () => onKey(row[i]),
                              child: ExcludeSemantics(
                                child: Container(
                                  height: 54,
                                  alignment: Alignment.center,
                                  decoration: ShapeDecoration(
                                    color: row[i] == '⌫' || row[i] == '.' ? p.fill : p.surface,
                                    shape: squircle(Radii.tile),
                                  ),
                                  child: row[i] == '⌫'
                                      ? Icon(CupertinoIcons.delete_left, color: p.text, size: 22)
                                      : Text(row[i] == '.' ? sep : row[i],
                                          style: TextStyles.title(p).copyWith(fontSize: 24, fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
