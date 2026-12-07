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
    final status = owes ? l.owes : (balance == 0 ? l.settled : l.inCredit);
    final entries = ledger.entriesFor(c.id);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        border: null,
        backgroundColor: p.bg,
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(44, 44),
          onPressed: () => context.push('/customer/${c.id}/edit'),
          child: Text(l.edit),
        ),
      ),
      child: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 140),
            children: [
              Center(child: Avatar(name: c.name, seed: c.id, size: 72)),
              const SizedBox(height: Space.m),
              Text(c.name, textAlign: TextAlign.center, style: TextStyles.title(p).copyWith(fontSize: 24)),
              if (c.phone != null || c.note != null) ...[
                const SizedBox(height: Space.xs),
                Text([c.phone, c.note].whereType<String>().join(' · '),
                    textAlign: TextAlign.center, style: TextStyles.caption(p).copyWith(fontSize: 14)),
              ],
              const SizedBox(height: Space.xl),
              Surface(
                padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.l),
                child: Column(
                  children: [
                    Semantics(
                      label: '${l.balance}: ${ledger.money(balance.abs())}, $status',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          Text(l.balance, style: TextStyles.section(p)),
                          const SizedBox(height: Space.s),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(ledger.money(balance.abs()),
                                style: TextStyles.hero(owes ? p.owes : (balance == 0 ? p.text : p.settled))),
                          ),
                          const SizedBox(height: Space.s),
                          StatusLabel(label: status, color: owes ? p.owes : p.settled),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.l),
                    Builder(
                      builder: (btnCtx) => PillButton(
                        label: l.remind,
                        icon: CupertinoIcons.paperplane_fill,
                        tone: ButtonTone.tinted,
                        onPressed: owes ? () => showReminder(btnCtx, c) : null,
                      ),
                    ),
                  ],
                ),
              ),
              SectionHeader(l.historyTitle),
              if (entries.isEmpty)
                Surface(
                  padding: const EdgeInsets.all(Space.xl),
                  child: Text(l.historyEmpty, textAlign: TextAlign.center, style: TextStyles.body(p).copyWith(color: p.muted)),
                )
              else
                GroupedList(inset: 64, children: [for (final e in entries) _EntryRow(entry: e)]),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassBar(
              child: Row(
                children: [
                  Expanded(
                    child: PillButton(
                      label: l.giveCredit,
                      icon: CupertinoIcons.plus,
                      tone: ButtonTone.owes,
                      onPressed: () => context.push('/customer/${c.id}/entry/new?type=credit'),
                    ),
                  ),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: PillButton(
                      label: l.getPayment,
                      icon: CupertinoIcons.minus,
                      tone: ButtonTone.settled,
                      onPressed: () => context.push('/customer/${c.id}/entry/new?type=payment'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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

    return Pressable(
      haptic: false,
      onPressed: () => context.push('/entry/${entry.id}/edit'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: ShapeDecoration(color: credit ? p.owesTint : p.settledTint, shape: squircle(12)),
              child: Icon(credit ? CupertinoIcons.arrow_up_right : CupertinoIcons.arrow_down_left, size: 16, color: color),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(credit ? l.gaveCreditLabel : l.gotPaymentLabel, style: TextStyles.headline(p).copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    [DateFormat.yMMMd(locale).format(entry.date), if (entry.note != null) entry.note!].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption(p),
                  ),
                ],
              ),
            ),
            Text('${credit ? '+' : '−'}${ledger.money(entry.amountMinor)}', style: TextStyles.amount(color, size: 16)),
          ],
        ),
      ),
    );
  }
}
