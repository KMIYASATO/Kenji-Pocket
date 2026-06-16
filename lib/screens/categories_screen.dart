import 'package:flutter/material.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                settings.accountName,
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatMoney(settings.currencySymbol, balance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Saldo total disponible',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: PeriodSelector(period: period, onChanged: onPeriodChanged),
        ),
        const SizedBox(height: 26),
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
        const SizedBox(height: 30),
        const Text(
          'Categorías',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visibleCategories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 18,
            crossAxisSpacing: 14,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, index) {
            final category = visibleCategories[index];
            final amount = totalsByCategory[category.id] ?? 0;
            final amountColor = category.type == MovementType.income
                ? const Color(0xFF10B981)
                : const Color(0xFFEF4444);
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onCategorySelected(category.id),
              child: Opacity(
                opacity: amount == 0 ? 0.55 : 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CategoryBadge(category: category),
                    const SizedBox(height: 9),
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
                    const SizedBox(height: 3),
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
            );
          },
        ),
      ],
    );
  }
}
