import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
import '../domain/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/ledger_controller.dart';
import 'reminder_sheet.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.customerId});
  final int customerId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);
    final c = ledger.customer(customerId);

    if (ledger.status == LoadStatus.loading) {
      return CupertinoPageScaffold(child: LoadingView(label: l.loading));
    }
    if (c == null) {
      return CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(),
        child: Center(
          child: StateMessage(icon: CupertinoIcons.person_crop_circle_badge_xmark, title: l.errorTitle, body: l.errorBody),
        ),
      );
    }

    final balance = ledger.balanceFor(c.id);
    final owes = balance > 0;
    final entries = ledger.entriesFor(c.id);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(c.name, overflow: TextOverflow.ellipsis),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: () => context.push('/customer/${c.id}/edit'),
          child: Text(l.edit),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Space.l),
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(Space.xl),
                    child: Column(
                      children: [
                        Text(l.balance, style: TextStyles.caption(p)),
                        const SizedBox(height: Space.xs),
                        Semantics(
                          label: '${l.balance}: ${ledger.money(balance.abs())}, ${owes ? l.owes : (balance == 0 ? l.settled : l.inCredit)}',
                          excludeSemantics: true,
                          child: Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(ledger.money(balance.abs()),
                                    style: TextStyles.display(p).copyWith(color: owes ? p.owes : p.settled)),
                              ),
                              const SizedBox(height: Space.s),
                              BalanceTag(label: owes ? l.owes : (balance == 0 ? l.settled : l.inCredit), owes: owes),
                            ],
                          ),
                        ),
                        if (c.phone != null || c.note != null) ...[
                          const SizedBox(height: Space.m),
                          if (c.phone != null) Text(c.phone!, style: TextStyles.body(p).copyWith(color: p.muted)),
                          if (c.note != null)
                            Text(c.note!, textAlign: TextAlign.center, style: TextStyles.caption(p)),
                        ],
                        const SizedBox(height: Space.l),
                        Builder(
                          builder: (btnCtx) => BigButton(
                            label: l.remind,
                            icon: CupertinoIcons.chat_bubble_text,
                            tone: ButtonTone.plain,
                            onPressed: owes ? () => showReminder(btnCtx, c) : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.xl),
                  Text(l.historyTitle, style: TextStyles.title(p)),
                  const SizedBox(height: Space.s),
                  if (entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.xl),
                      child: Text(l.historyEmpty, textAlign: TextAlign.center, style: TextStyles.body(p).copyWith(color: p.muted)),
                    )
                  else
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            if (i > 0) Container(height: 1, margin: const EdgeInsets.only(left: 60), color: p.divider),
                            _EntryRow(entry: entries[i]),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.l, Space.m),
              decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.divider))),
              child: Row(
                children: [
                  Expanded(
                    child: BigButton(
                      label: l.giveCredit,
                      icon: CupertinoIcons.plus,
                      tone: ButtonTone.owes,
                      onPressed: () => context.push('/customer/${c.id}/entry/new?type=credit'),
                    ),
                  ),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: BigButton(
                      label: l.getPayment,
                      icon: CupertinoIcons.minus,
                      tone: ButtonTone.settled,
                      onPressed: () => context.push('/customer/${c.id}/entry/new?type=payment'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});
  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);
    final credit = entry.type == EntryType.credit;
    final color = credit ? p.owes : p.settled;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () => context.push('/entry/${entry.id}/edit'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: credit ? p.owesTint : p.settledTint, shape: BoxShape.circle),
              child: Icon(credit ? CupertinoIcons.arrow_up_right : CupertinoIcons.arrow_down_left, size: 16, color: color),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(credit ? l.gaveCreditLabel : l.gotPaymentLabel, style: TextStyles.headline(p).copyWith(fontSize: 15)),
                  Text(
                    [DateFormat.yMMMd(locale).format(entry.date), if (entry.note != null) entry.note!].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption(p),
                  ),
                ],
              ),
            ),
            Text('${credit ? '+' : '−'}${ledger.money(entry.amountMinor)}', style: TextStyles.amount(p, color, size: 16)),
          ],
        ),
      ),
    );
  }
}
