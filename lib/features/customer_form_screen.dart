import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../core/phone.dart';
import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/ledger_controller.dart';

/// Add (customerId == null) or edit a customer.
class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.customerId});
  final int? customerId;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();
  String? _nameError, _phoneError;
  DateTime? _due, _originalDue;
  bool _saving = false, _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final c = widget.customerId == null ? null : LedgerScope.read(context).customer(widget.customerId!);
    _name.text = c?.name ?? '';
    _phone.text = c?.phone ?? '';
    _note.text = c?.note ?? '';
    _due = _originalDue = c?.dueDate;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _clean(TextEditingController t) => t.text.trim().isEmpty ? null : t.text.trim();

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l.nameRequired : null;
      _phoneError = _phone.text.trim().isNotEmpty && !isValidPhone(_phone.text) ? l.phoneInvalid : null;
    });
    if (_nameError != null || _phoneError != null) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _saving = true);
    final ledger = LedgerScope.read(context);
    try {
      if (widget.customerId == null) {
        final id = await ledger.addCustomer(name: _name.text.trim(), phone: _clean(_phone), note: _clean(_note), dueDate: _due);
        await _askNotificationsIfNeeded(ledger);
        HapticFeedback.lightImpact();
        if (mounted) context.pushReplacement('/customer/$id');
      } else {
        final c = ledger.customer(widget.customerId!)!;
        await ledger.updateCustomer(c.copyWith(name: _name.text.trim()).withOptional(phone: _clean(_phone), note: _clean(_note), dueDate: _due));
        await _askNotificationsIfNeeded(ledger);
        HapticFeedback.lightImpact();
        if (mounted) context.pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        await showMessage(context, l.errorBody, ok: l.ok);
      }
    }
  }

  /// First time a promised date is set: ask iOS for notification permission.
  Future<void> _askNotificationsIfNeeded(LedgerController ledger) async {
    if (kIsWeb || _due == null || _due == _originalDue) return;
    final l = AppLocalizations.of(context);
    final granted = await ledger.requestNotificationPermission();
    if (!granted && mounted) await showMessage(context, l.notifDenied, ok: l.ok);
  }

  Future<void> _pickDue() async {
    final l = AppLocalizations.of(context);
    final p = Palette.of(context);
    final now = LedgerScope.read(context).now;
    final today = DateTime(now.year, now.month, now.day);
    final initial = _due != null && !_due!.isBefore(today) ? _due! : today.add(const Duration(days: 7));
    var picked = initial;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 320,
        color: p.surface,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(alignment: Alignment.centerRight, child: CupertinoButton(onPressed: () => Navigator.pop(ctx), child: Text(l.done))),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initial,
                  minimumDate: today,
                  onDateTimeChanged: (d) => picked = DateTime(d.year, d.month, d.day),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    setState(() => _due = picked);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.read(context);
    final c = ledger.customer(widget.customerId!)!;
    final ok = await confirmDestructive(context,
        title: l.deleteCustomerTitle(c.name), body: l.deleteCustomerBody, confirm: l.delete, cancel: l.cancel);
    if (!ok || !mounted) return;
    await ledger.deleteCustomer(c.id);
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.of(context);
    final editing = widget.customerId != null;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        border: null,
        backgroundColor: p.bg,
        middle: Text(editing ? l.editCustomer : l.newCustomer),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: () => context.pop(),
          child: Text(l.cancel),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: _saving ? null : _save,
          child: _saving ? const CupertinoActivityIndicator() : Text(l.save, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Space.l),
          children: [
            LabeledField(
              label: l.nameLabel,
              error: _nameError,
              child: AppTextField(
                controller: _name,
                placeholder: l.namePlaceholder,
                autofocus: !editing,
                hasError: _nameError != null,
                textCapitalization: TextCapitalization.words,
                prefix: CupertinoIcons.person,
              ),
            ),
            const SizedBox(height: Space.l),
            LabeledField(
              label: l.phoneLabel,
              error: _phoneError,
              child: AppTextField(
                controller: _phone,
                placeholder: l.phonePlaceholder,
                keyboardType: TextInputType.phone,
                prefix: CupertinoIcons.phone,
                hasError: _phoneError != null,
              ),
            ),
            const SizedBox(height: Space.l),
            LabeledField(
              label: l.noteLabel,
              child: AppTextField(controller: _note, placeholder: l.notePlaceholder, maxLines: 4),
            ),
            const SizedBox(height: Space.l),
            LabeledField(
              label: l.dueDateLabel,
              child: Row(
                children: [
                  Expanded(
                    child: Pressable(
                      onPressed: _pickDue,
                      semanticLabel: '${l.dueDateLabel}: ${_due == null ? l.dueDateNone : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(_due!)}',
                      child: ExcludeSemantics(
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: Space.l),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(Radii.field),
                            border: Border.all(color: p.divider),
                          ),
                          child: Row(
                            children: [
                              Icon(CupertinoIcons.calendar_badge_plus, size: 18, color: p.muted),
                              const SizedBox(width: Space.m),
                              Text(
                                _due == null ? l.dueDateNone : DateFormat.yMMMEd(Localizations.localeOf(context).toLanguageTag()).format(_due!),
                                style: TextStyles.body(p).copyWith(color: _due == null ? p.muted : p.text),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_due != null) ...[
                    const SizedBox(width: Space.s),
                    Pressable(
                      onPressed: () => setState(() => _due = null),
                      semanticLabel: l.clearDueDate,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: ShapeDecoration(color: p.fill, shape: squircle(Radii.field)),
                        child: Icon(CupertinoIcons.xmark, size: 18, color: p.text),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Space.xl),
            PillButton(label: l.save, onPressed: _saving ? null : _save),
            if (editing) ...[
              const SizedBox(height: Space.xl),
              Pressable(
                onPressed: _delete,
                semanticLabel: l.deleteCustomer,
                child: Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(color: p.owesTint, shape: const StadiumBorder()),
                  child: ExcludeSemantics(
                    child: Text(l.deleteCustomer, style: TextStyles.headline(p).copyWith(color: p.owes)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
