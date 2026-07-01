import 'package:flutter/material.dart';

import '../design_system.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/category_badge.dart';
import '../widgets/donut_chart.dart';
import '../widgets/period_selector.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.period,
    required this.settings,
    required this.categories,
    required this.movements,
    required this.onPeriodChanged,
    required this.onCategorySelected,
  });

  final DateTime period;
  final AppSettings settings;
  final List<CategoryItem> categories;
  final List<Movement> movements;
  final ValueChanged<DateTime> onPeriodChanged;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final periodMovements = movementsForMonth(movements, period);
    final incomeTotal = totalForType(periodMovements, MovementType.income);
    final expenseTotal = totalForType(periodMovements, MovementType.expense);
    final balance = totalBalance(movements, settings);
    final visibleCategories = categories
        .where((category) => category.visible)
        .toList();
    final totalsByCategory = <String, double>{};
    for (final movement in periodMovements) {
      totalsByCategory.update(
        movement.categoryId,
        (value) => value + movement.amount,
        ifAbsent: () => movement.amount,
      );
    }
    final segments = visibleCategories
        .where((category) => category.type == MovementType.expense)
        .map(
          (category) => DonutSegment(
            category: category,
            amount: totalsByCategory[category.id] ?? 0,
          ),
        )
        .where((segment) => segment.amount > 0)
        .toList();

    return ListView(
      padding: kpPagePadding,
      children: [
        Container(
          padding: const EdgeInsets.all(KpSpace.x3),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1D4ED8), KpColors.primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(KpRadius.xl),
            boxShadow: const [
              BoxShadow(
                color: Color(0x302563EB),
                blurRadius: 30,
                offset: Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: KpSpace.x2,
                  vertical: KpSpace.x1,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: KpSpace.x1),
                    Text(
                      settings.accountName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KpSpace.x3),
              const Text(
                'Saldo total',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: KpSpace.x1),
              Text(
                formatMoney(settings.currencySymbol, balance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: KpSpace.x3),
              Row(
                children: [
                  Expanded(
                    child: _FinancePill(
                      icon: Icons.trending_up_rounded,
                      label: 'Ingresos',
                      value: incomeTotal,
                      symbol: settings.currencySymbol,
                      color: KpColors.success,
                    ),
                  ),
                  const SizedBox(width: KpSpace.x1),
                  Expanded(
                    child: _FinancePill(
                      icon: Icons.trending_down_rounded,
                      label: 'Gastos',
                      value: expenseTotal,
                      symbol: settings.currencySymbol,
                      color: KpColors.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: KpSpace.x3),
        Center(
          child: PeriodSelector(period: period, onChanged: onPeriodChanged),
        ),
        const SizedBox(height: KpSpace.x4),
        Center(
          child: GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    segments.isEmpty
                        ? 'Aún no hay gastos en este periodo.'
                        : segments
                              .map(
                                (segment) =>
                                    '${segment.category.name}: ${formatMoney(settings.currencySymbol, segment.amount)}',
                              )
                              .join(' · '),
                  ),
                ),
              );
            },
            child: DonutChart(
              segments: segments,
              total: expenseTotal,
              currencySymbol: settings.currencySymbol,
            ),
          ),
        ),
        const SizedBox(height: KpSpace.x4),
        const KpSectionHeader(title: 'Categorías'),
        const SizedBox(height: KpSpace.x2),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visibleCategories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: KpSpace.x2,
            crossAxisSpacing: KpSpace.x2,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final category = visibleCategories[index];
            final amount = totalsByCategory[category.id] ?? 0;
            final amountColor = category.type == MovementType.income
                ? const Color(0xFF10B981)
                : const Color(0xFFEF4444);
            return InkWell(
              borderRadius: BorderRadius.circular(KpRadius.lg),
              onTap: () => onCategorySelected(category.id),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: amount == 0 ? 0.52 : 1,
                child: Container(
                  padding: const EdgeInsets.all(KpSpace.x1),
                  decoration: kpSurface(color: KpColors.surface),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CategoryBadge(category: category),
                      const SizedBox(height: KpSpace.x1),
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatMoney(settings.currencySymbol, amount),
                        style: TextStyle(
                          color: amountColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _FinancePill extends StatelessWidget {
  const _FinancePill({
    required this.icon,
    required this.label,
    required this.value,
    required this.symbol,
    required this.color,
  });

  final IconData icon;
  final String label;
  final double value;
  final String symbol;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KpSpace.x2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(KpRadius.md),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: KpSpace.x1),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  formatMoney(symbol, value),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
