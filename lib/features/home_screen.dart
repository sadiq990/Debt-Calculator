import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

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

    final Widget body = switch (ledger.status) {
      LoadStatus.loading => SliverFillRemaining(child: LoadingView(label: l.loading)),
      LoadStatus.error => SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: StateMessage(
              icon: CupertinoIcons.exclamationmark_triangle,
              title: l.errorTitle,
              body: l.errorBody,
              action: BigButton(label: l.retry, onPressed: ledger.load),
            ),
          ),
        ),
      LoadStatus.ready when ledger.customers.isEmpty => SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: StateMessage(
              icon: CupertinoIcons.book,
              title: l.emptyTitle,
              body: l.emptyBody,
              action: BigButton(
                label: l.addCustomer,
                icon: CupertinoIcons.person_add,
                onPressed: () => context.push('/customer/new'),
              ),
            ),
          ),
        ),
      LoadStatus.ready => _list(context, ledger, l),
    };

    final hasCustomers = ledger.status == LoadStatus.ready && ledger.customers.isNotEmpty;

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Text(l.customersTitle),
                border: null,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(44, 44),
                  onPressed: () => context.push('/settings'),
                  child: Icon(CupertinoIcons.gear, semanticLabel: l.settingsTitle, color: p.primary),
                ),
              ),
              if (hasCustomers) ...[
                SliverToBoxAdapter(child: _SummaryCard(summary: ledger.summary)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
                  sliver: SliverToBoxAdapter(
                    child: CupertinoSearchTextField(
                      controller: _query,
                      placeholder: l.searchPlaceholder,
                      style: TextStyles.body(p),
                    ),
                  ),
                ),
              ],
              body,
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          if (hasCustomers)
            Positioned(
              left: Space.l,
              right: Space.l,
              bottom: MediaQuery.paddingOf(context).bottom + Space.l,
              child: BigButton(
                label: l.addCustomer,
                icon: CupertinoIcons.person_add,
                onPressed: () => context.push('/customer/new'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, LedgerController ledger, AppLocalizations l) {
    final results = search(ledger.customers, _query.text);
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
      sliver: SliverList.separated(
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: Space.s),
        itemBuilder: (context, i) => _CustomerRow(customer: results[i]),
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
    final onCard = p.onPrimary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 0),
      child: Container(
        padding: const EdgeInsets.all(Space.xl),
        decoration: BoxDecoration(
          color: p.primary,
          borderRadius: BorderRadius.circular(Radii.card + 4),
          boxShadow: [BoxShadow(color: p.primary.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.totalOwed, style: TextStyles.caption(p).copyWith(color: onCard.withValues(alpha: 0.75))),
              const SizedBox(height: Space.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(ledger.money(summary.totalOwedMinor), style: TextStyles.display(p).copyWith(color: onCard)),
              ),
              const SizedBox(height: Space.xs),
              Text(l.customersWithDebt(summary.debtorCount),
                  style: TextStyles.body(p).copyWith(color: onCard.withValues(alpha: 0.85))),
              const SizedBox(height: Space.l),
              Container(height: 1, color: onCard.withValues(alpha: 0.15)),
              const SizedBox(height: Space.m),
              Row(
                children: [
                  Expanded(child: _Stat(label: l.todayCredit, value: ledger.money(summary.todayCreditMinor), icon: CupertinoIcons.arrow_up_right, color: onCard)),
                  Expanded(child: _Stat(label: l.todayPayments, value: ledger.money(summary.todayPaymentMinor), icon: CupertinoIcons.arrow_down_left, color: onCard)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon, required this.color});
  final String label, value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: color.withValues(alpha: 0.75)),
        const SizedBox(width: Space.xs),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyles.caption(p).copyWith(color: color.withValues(alpha: 0.7))),
              Text(value, overflow: TextOverflow.ellipsis, style: TextStyles.amount(p, color, size: 16)),
            ],
          ),
        ),
      ],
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
    final initials = customer.name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.characters.first.toUpperCase()).join();

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () => context.push('/customer/${customer.id}'),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: Space.m),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: owes ? p.owesTint : p.settledTint, shape: BoxShape.circle),
              child: Text(initials, style: TextStyles.headline(p).copyWith(color: owes ? p.owes : p.settled, fontSize: 15)),
            ),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.headline(p)),
                  if (customer.phone != null)
                    Text(customer.phone!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyles.caption(p)),
                ],
              ),
            ),
            const SizedBox(width: Space.s),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(ledger.money(balance.abs()), style: TextStyles.amount(p, owes ? p.owes : p.settled)),
                const SizedBox(height: 2),
                BalanceTag(
                  label: owes ? l.owes : (balance == 0 ? l.settled : l.inCredit),
                  owes: owes,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
