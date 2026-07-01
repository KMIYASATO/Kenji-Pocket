import 'package:flutter/material.dart';

import '../design_system.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/bar_chart.dart';
import '../widgets/category_badge.dart';
import '../widgets/period_selector.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({
    super.key,
    required this.period,
    required this.settings,
    required this.categories,
    required this.movements,
    required this.onPeriodChanged,
  });

  final DateTime period;
  final AppSettings settings;
  final List<CategoryItem> categories;
  final List<Movement> movements;
  final ValueChanged<DateTime> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final current = movementsForMonth(movements, period);
    final income = totalForType(current, MovementType.income);
    final expense = totalForType(current, MovementType.expense);
    final balance = income - expense;
    final chartData = List.generate(6, (index) {
      final month = addMonths(period, index - 5);
      final monthMovements = movementsForMonth(movements, month);
      return MonthlyBarData(
        month: month,
        income: totalForType(monthMovements, MovementType.income),
        expense: totalForType(monthMovements, MovementType.expense),
      );
    });

    final totals = <String, double>{};
    for (final movement in current.where(
      (movement) => movement.type == MovementType.expense,
    )) {
      totals.update(
        movement.categoryId,
        (value) => value + movement.amount,
        ifAbsent: () => movement.amount,
      );
    }
    final topCategories = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: kpPagePadding,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Resumen', style: KpText.title)),
            PeriodSelector(period: period, onChanged: onPeriodChanged),
          ],
        ),
        const SizedBox(height: KpSpace.x3),
        Container(
          padding: const EdgeInsets.all(KpSpace.x2),
          decoration: kpSurface(color: KpColors.surface),
          child: Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Ingresos',
                  icon: Icons.trending_up_rounded,
                  value: income,
                  color: KpColors.success,
                  symbol: settings.currencySymbol,
                ),
              ),
              const SizedBox(width: KpSpace.x1),
              Expanded(
                child: _SummaryMetric(
                  label: 'Gastos',
                  icon: Icons.trending_down_rounded,
                  value: expense,
                  color: KpColors.danger,
                  symbol: settings.currencySymbol,
                ),
              ),
              const SizedBox(width: KpSpace.x1),
              Expanded(
                child: _SummaryMetric(
                  label: 'Balance',
                  icon: Icons.account_balance_wallet_rounded,
                  value: balance,
                  color: balance >= 0 ? KpColors.success : KpColors.danger,
                  symbol: settings.currencySymbol,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: KpSpace.x3),
        const KpSectionHeader(title: 'Últimos 6 meses'),
        const SizedBox(height: KpSpace.x2),
        Container(
          padding: const EdgeInsets.all(KpSpace.x2),
          decoration: kpSurface(),
          child: Column(
            children: [
              const Row(
                children: [
                  _Legend(color: KpColors.success, label: 'Ingresos'),
                  SizedBox(width: KpSpace.x2),
                  _Legend(color: KpColors.danger, label: 'Gastos'),
                ],
              ),
              MonthlyBarChart(data: chartData),
            ],
          ),
        ),
        const SizedBox(height: KpSpace.x3),
        const KpSectionHeader(title: 'Top gastos'),
        const SizedBox(height: KpSpace.x2),
        if (topCategories.isEmpty)
          Container(
            padding: const EdgeInsets.all(KpSpace.x3),
            decoration: kpSurface(color: KpColors.surfaceVariant),
            child: const Text(
              'Aún no hay gastos registrados este mes.',
              style: KpText.secondary,
              textAlign: TextAlign.center,
            ),
          )
        else
          ...topCategories.take(3).map((entry) {
            final category = categoryById(categories, entry.key);
            final percent = expense == 0 ? 0 : (entry.value / expense) * 100;
            return Container(
              margin: const EdgeInsets.only(bottom: KpSpace.x1),
              padding: const EdgeInsets.all(KpSpace.x2),
              decoration: kpSurface(radius: KpRadius.md),
              child: Row(
                children: [
                  CategoryBadge(category: category, size: 40),
                  const SizedBox(width: KpSpace.x2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name, style: KpText.bodyStrong),
                        Text(
                          '${percent.toStringAsFixed(1)}% del total',
                          style: KpText.label,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatMoney(settings.currencySymbol, entry.value),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.icon,
    required this.value,
    required this.color,
    required this.symbol,
  });

  final String label;
  final IconData icon;
  final double value;
  final Color color;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: KpSpace.x1),
        Text(label, style: KpText.label),
        const SizedBox(height: 4),
        Text(
          formatMoney(symbol, value),
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: KpText.label),
      ],
    );
  }
}
