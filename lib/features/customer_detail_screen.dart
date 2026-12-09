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
    final debt = ledger.statusFor(c);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final status = !owes ? (balance == 0 ? l.settled : l.inCredit) : (debt.overdue ? l.overdue : l.owes);
    final entries = ledger.entriesFor(c.id);

    const white = Color(0xFFFFFFFF);
    final balanceColor = owes ? const Color(0xFFFF8A7E) : (balance == 0 ? white : const Color(0xFF6BE3A4));

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        border: null,
        backgroundColor: p.bg,
        leading: BackToHome(label: l.back, onHome: () => context.go('/')),
        middle: Text(c.name, overflow: TextOverflow.ellipsis),
      ),
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 140),
            children: [
              Container(
                padding: const EdgeInsets.all(Space.xl),
                decoration: ShapeDecoration(
                  shape: squircle(Radii.hero, side: p.dark ? BorderSide(color: p.divider, width: 0.5) : BorderSide.none),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.heroTop, p.hero]),
                  shadows: p.dark ? null : [BoxShadow(color: p.hero.withValues(alpha: 0.22), blurRadius: 30, offset: const Offset(0, 14))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Avatar(name: c.name, seed: c.id, size: 48),
                        const SizedBox(width: Space.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyles.title(p).copyWith(color: white, fontSize: 20)),
                              if (c.phone != null || c.note != null)
                                Text([c.phone, c.note].whereType<String>().join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: TextStyles.caption(p).copyWith(color: white.withValues(alpha: 0.6))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xl),
                    Semantics(
                      label: '${l.balance}: ${ledger.money(balance.abs())}, $status',
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(l.balance, style: TextStyles.section(p).copyWith(color: white.withValues(alpha: 0.6))),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: ShapeDecoration(
                                  color: debt.overdue ? p.owes : (owes ? p.highlight : white.withValues(alpha: 0.12)),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(status,
                                    style: TextStyles.caption(p).copyWith(
                                        fontSize: 12, fontWeight: FontWeight.w600, color: owes && !debt.overdue ? const Color(0xFF0B0C0E) : white)),
                              ),
                            ],
                          ),
                          const SizedBox(height: Space.s),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(ledger.money(balance.abs()), style: TextStyles.hero(balanceColor)),
                          ),
                          if (owes && (c.dueDate != null || (debt.quietDays ?? 0) > 0)) ...[
                            const SizedBox(height: Space.s),
                            Row(
                              children: [
                                Icon(c.dueDate != null ? CupertinoIcons.calendar : CupertinoIcons.clock,
                                    size: 14, color: white.withValues(alpha: 0.7)),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    c.dueDate != null
                                        ? l.dueOn(DateFormat.yMMMd(locale).format(c.dueDate!))
                                        : l.quietDays(debt.quietDays!),
                                    style: TextStyles.caption(p).copyWith(color: white.withValues(alpha: 0.75)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Row(
                      children: [
                        Expanded(
                          child: Builder(
                            builder: (btnCtx) => _HeroAction(
                              icon: CupertinoIcons.paperplane_fill,
                              label: l.remind,
                              onPressed: owes ? () => showReminder(btnCtx, c) : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.s),
                        Expanded(
                          child: Builder(
                            builder: (btnCtx) => _HeroAction(
                              icon: CupertinoIcons.doc_text,
                              label: l.statement,
                              onPressed: entries.isEmpty ? null : () => shareStatement(btnCtx, c),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.s),
                        Expanded(
                          child: _HeroAction(
                            icon: CupertinoIcons.pencil,
                            label: l.edit,
                            onPressed: () => context.push('/customer/${c.id}/edit'),
                          ),
                        ),
                      ],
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
                      onPressed: () => context.push('/customer/${c.id}/entry/new?type=credit'),
                    ),
                  ),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: PillButton(
                      label: l.getPayment,
                      icon: CupertinoIcons.arrow_down_left,
                      tone: ButtonTone.tinted,
                      iconColor: p.settled,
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

class _HeroAction extends StatelessWidget {
  const _HeroAction({required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    const white = Color(0xFFFFFFFF);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      child: ExcludeSemantics(
        child: Container(
          height: 64,
          decoration: ShapeDecoration(color: white.withValues(alpha: 0.1), shape: squircle(Radii.tile)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: white),
              const SizedBox(height: 4),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyles.headline(p).copyWith(color: white, fontSize: 13)),
            ],
          ),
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
