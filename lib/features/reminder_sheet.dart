import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:intl/intl.dart';

import '../design_system/widgets.dart';
import '../domain/models.dart';
import '../domain/reminder.dart';
import '../domain/statement.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/ledger_controller.dart';

/// One tap → WhatsApp / Messages / share sheet with a ready message.
Future<void> showReminder(BuildContext context, Customer c) async {
  final l = AppLocalizations.of(context);
  final ledger = LedgerScope.read(context);
  final balance = ledger.balanceFor(c.id);
  if (balance <= 0) {
    return showMessage(context, l.nothingToRemind(c.name), ok: l.ok);
  }
  final shop = ledger.shopName.isEmpty ? l.defaultShopName : ledger.shopName;
  final text = l.reminderText(c.name, shop, ledger.money(balance));
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

  Future<void> share() => SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));

  Future<void> open(Uri uri, String app) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
    if (!ok && context.mounted) await showMessage(context, l.couldNotOpen(app), ok: l.ok);
  }

  final phone = c.phone;
  if (phone == null || phone.isEmpty) return share();

  await showCupertinoModalPopup<void>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(l.remindVia),
      message: Text(text),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(ctx);
            open(whatsappUri(phone, text), l.whatsapp);
          },
          child: Text(l.whatsapp),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(ctx);
            open(smsUri(phone, text), l.sms);
          },
          child: Text(l.sms),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(ctx);
            share();
          },
          child: Text(l.shareOther),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
    ),
  );
}

/// Shares a plain-text statement (all entries + balance) via the share sheet.
Future<void> shareStatement(BuildContext context, Customer c) async {
  final l = AppLocalizations.of(context);
  final ledger = LedgerScope.read(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  final balance = ledger.balanceFor(c.id);
  final shop = ledger.shopName.isEmpty ? l.defaultShopName : ledger.shopName;
  final dateFmt = DateFormat.yMMMd(locale);
  final text = buildStatement(
    title: l.statementTitle(shop, c.name),
    entries: ledger.entriesFor(c.id),
    money: ledger.money,
    date: dateFmt.format,
    footer: balance > 0 ? l.statementBalance(ledger.money(balance)) : l.statementSettled(ledger.money(balance.abs())),
    dueLine: balance > 0 && c.dueDate != null ? l.statementDue(dateFmt.format(c.dueDate!)) : null,
  );
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  await SharePlus.instance.share(ShareParams(text: text, subject: l.statementTitle(shop, c.name), sharePositionOrigin: origin));
}
