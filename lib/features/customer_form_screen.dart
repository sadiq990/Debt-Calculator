import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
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
        final id = await ledger.addCustomer(name: _name.text.trim(), phone: _clean(_phone), note: _clean(_note));
        HapticFeedback.lightImpact();
        if (mounted) context.pushReplacement('/customer/$id');
      } else {
        final c = ledger.customer(widget.customerId!)!;
        await ledger.updateCustomer(c.copyWith(name: _name.text.trim()).withOptional(phone: _clean(_phone), note: _clean(_note)));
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
