import 'package:flutter/material.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Resumen',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            PeriodSelector(period: period, onChanged: onPeriodChanged),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Ingresos',
                  value: income,
                  color: const Color(0xFF10B981),
                  symbol: settings.currencySymbol,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'Gastos',
                  value: expense,
                  color: const Color(0xFFEF4444),
                  symbol: settings.currencySymbol,
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'Balance',
                  value: balance,
                  color: balance >= 0
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                  symbol: settings.currencySymbol,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Últimos 6 meses',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  _Legend(color: Color(0xFF10B981), label: 'Ingresos'),
                  SizedBox(width: 16),
                  _Legend(color: Color(0xFFEF4444), label: 'Gastos'),
                ],
              ),
              MonthlyBarChart(data: chartData),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Top gastos del periodo',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (topCategories.isEmpty)
          const Text(
            'Aún no hay gastos registrados para este mes.',
            style: TextStyle(color: Color(0xFF94A3B8)),
          )
        else
          ...topCategories.take(3).map((entry) {
            final category = categoryById(categories, entry.key);
            final percent = expense == 0 ? 0 : (entry.value / expense) * 100;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  CategoryBadge(category: category, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${percent.toStringAsFixed(1)}% del total',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                          ),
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
    required this.value,
    required this.color,
    required this.symbol,
  });

  final String label;
  final double value;
  final Color color;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
        ),
        const SizedBox(height: 6),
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
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }
}
