import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../design_system/tokens.dart';
import '../design_system/widgets.dart';
import '../domain/ledger_math.dart';
import '../domain/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/ledger_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _query = TextEditingController();
  bool _overdueOnly = false;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);
    final hasCustomers = ledger.status == LoadStatus.ready && ledger.customers.isNotEmpty;

    final Widget body = switch (ledger.status) {
      LoadStatus.loading => SliverFillRemaining(child: LoadingView(label: l.loading)),
      LoadStatus.error => SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: StateMessage(
              icon: CupertinoIcons.exclamationmark_triangle_fill,
              title: l.errorTitle,
              body: l.errorBody,
              action: PillButton(label: l.retry, expand: false, onPressed: ledger.load),
            ),
          ),
        ),
      LoadStatus.ready when !hasCustomers => SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: StateMessage(
              icon: CupertinoIcons.book_fill,
              title: l.emptyTitle,
              body: l.emptyBody,
              action: PillButton(
                label: l.addCustomer,
                icon: CupertinoIcons.add,
                expand: false,
                onPressed: () => context.push('/customer/new'),
              ),
            ),
          ),
        ),
      LoadStatus.ready => _list(context, ledger, l),
    };

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Text(l.customersTitle),
                border: null,
                backgroundColor: p.bg.withValues(alpha: 0.8),
                trailing: _CircleIconButton(
                  icon: CupertinoIcons.gear_alt_fill,
                  label: l.settingsTitle,
                  onPressed: () => context.push('/settings'),
                ),
              ),
              if (hasCustomers) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 0),
                  sliver: SliverToBoxAdapter(child: _SummaryCard(summary: ledger.summary)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.l, Space.xl, Space.l, Space.m),
                  sliver: SliverToBoxAdapter(
                    child: AppTextField(
                      controller: _query,
                      placeholder: l.searchPlaceholder,
                      prefix: CupertinoIcons.search,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.m),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        _FilterChip(label: l.filterAll, selected: !_overdueOnly, onTap: () => setState(() => _overdueOnly = false)),
                        const SizedBox(width: Space.s),
                        _FilterChip(
                          label: l.filterOverdue,
                          count: ledger.overdueCustomers.length,
                          selected: _overdueOnly,
                          onTap: () => setState(() => _overdueOnly = true),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              body,
              SliverToBoxAdapter(child: SizedBox(height: hasCustomers ? 120 : 0)),
            ],
          ),
          if (hasCustomers)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassBar(
                child: PillButton(
                  label: l.addCustomer,
                  icon: CupertinoIcons.add,
                  onPressed: () => context.push('/customer/new'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, LedgerController ledger, AppLocalizations l) {
    final results = search(_overdueOnly ? ledger.overdueCustomers : ledger.customers, _query.text);
    if (results.isEmpty && _overdueOnly && _query.text.trim().isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: StateMessage(icon: CupertinoIcons.checkmark_seal_fill, title: l.noOverdueTitle, body: l.noOverdueBody),
      );
    }
    if (results.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: StateMessage(
          icon: CupertinoIcons.search,
          title: l.noResultsTitle,
          body: l.noResultsBody(_query.text.trim()),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      sliver: SliverToBoxAdapter(
        child: GroupedList(
          inset: 76,
          children: [for (final c in results) _CustomerRow(customer: c)],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.count});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fg = selected ? p.onInk : p.text;
    return Semantics(
      selected: selected,
      child: Pressable(
        onPressed: onTap,
        semanticLabel: count == null ? label : '$label, $count',
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: Motion.of(context, Motion.standard),
            curve: Motion.curve,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: ShapeDecoration(color: selected ? p.ink : p.surface, shape: const StadiumBorder()),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyles.headline(p).copyWith(fontSize: 14, color: fg)),
                if (count != null && count! > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: ShapeDecoration(color: p.owes, shape: const StadiumBorder()),
                    child: Text('$count',
                        textAlign: TextAlign.center,
                        style: TextStyles.caption(p).copyWith(color: const Color(0xFFFFFFFF), fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: ShapeDecoration(color: p.fill, shape: const CircleBorder()),
            child: Icon(icon, size: 18, color: p.text),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});
  final Summary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);
    const white = Color(0xFFFFFFFF);

    return Container(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.l),
      decoration: ShapeDecoration(
        shape: squircle(Radii.hero, side: p.dark ? BorderSide(color: p.divider, width: 0.5) : BorderSide.none),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.heroTop, p.hero],
        ),
        shadows: p.dark ? null : [BoxShadow(color: p.hero.withValues(alpha: 0.22), blurRadius: 30, offset: const Offset(0, 14))],
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l.totalOwed, style: TextStyles.section(p).copyWith(color: white.withValues(alpha: 0.6))),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: ShapeDecoration(color: p.highlight, shape: const StadiumBorder()),
                  child: Text(
                    l.customersWithDebt(summary.debtorCount),
                    style: TextStyles.caption(p).copyWith(color: const Color(0xFF0B0C0E), fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.m),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(ledger.money(summary.totalOwedMinor), style: TextStyles.hero(white)),
            ),
            const SizedBox(height: Space.xl),
            Row(
              children: [
                Expanded(child: _Stat(label: l.todayCredit, value: ledger.money(summary.todayCreditMinor), icon: CupertinoIcons.arrow_up_right)),
                const SizedBox(width: Space.s),
                Expanded(child: _Stat(label: l.todayPayments, value: ledger.money(summary.todayPaymentMinor), icon: CupertinoIcons.arrow_down_left)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});
  final String label, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    const white = Color(0xFFFFFFFF);
    return Container(
      padding: const EdgeInsets.all(Space.m),
      decoration: ShapeDecoration(color: white.withValues(alpha: 0.08), shape: squircle(Radii.tile)),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: ShapeDecoration(color: white.withValues(alpha: 0.1), shape: const CircleBorder()),
            child: Icon(icon, size: 15, color: white),
          ),
          const SizedBox(width: Space.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption(p).copyWith(color: white.withValues(alpha: 0.6), fontSize: 12)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: TextStyles.amount(white, size: 16)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledger = LedgerScope.of(context);
    final p = Palette.of(context);
    final balance = ledger.balanceFor(customer.id);
    final owes = balance > 0;
    final debt = ledger.statusFor(customer);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final status = !owes
        ? (balance == 0 ? l.settled : l.inCredit)
        : debt.overdue
            ? l.overdue
            : customer.dueDate != null
                ? l.dueOn(DateFormat.MMMd(locale).format(customer.dueDate!))
                : l.owes;
    final statusColor = !owes ? p.settled : (debt.overdue ? p.owes : (customer.dueDate != null ? p.highlightInk : p.owes));

    return Pressable(
      onPressed: () => context.push('/customer/${customer.id}'),
      haptic: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 14),
        child: Row(
          children: [
            Avatar(name: customer.name, seed: customer.id),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.headline(p)),
                  const SizedBox(height: 2),
                  Text(customer.phone ?? customer.note ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.caption(p)),
                ],
              ),
            ),
            const SizedBox(width: Space.s),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(ledger.money(balance.abs()), style: TextStyles.amount(owes ? p.text : p.muted)),
                const SizedBox(height: 3),
                StatusLabel(label: status, color: statusColor, strong: debt.overdue),
              ],
            ),
            const SizedBox(width: Space.xs),
            Icon(CupertinoIcons.chevron_forward, size: 14, color: p.muted.withValues(alpha: 0.6)),
          ],
        ),
      ),
    );
  }
}
