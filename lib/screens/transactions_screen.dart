import 'package:flutter/material.dart';

import '../design_system.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/category_badge.dart';
import '../widgets/period_selector.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.period,
    required this.settings,
    required this.categories,
    required this.movements,
    required this.categoryFilterId,
    required this.onPeriodChanged,
    required this.onClearFilter,
    required this.onEdit,
    required this.onDelete,
  });

  final DateTime period;
  final AppSettings settings;
  final List<CategoryItem> categories;
  final List<Movement> movements;
  final String? categoryFilterId;
  final ValueChanged<DateTime> onPeriodChanged;
  final VoidCallback onClearFilter;
  final ValueChanged<Movement> onEdit;
  final ValueChanged<String> onDelete;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDelete(Movement movement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: const Text('Se borrará de este dispositivo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: KpColors.danger),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) widget.onDelete(movement.id);
    return confirmed == true;
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered =
        movementsForMonth(widget.movements, widget.period)
            .where(
              (movement) =>
                  widget.categoryFilterId == null ||
                  movement.categoryId == widget.categoryFilterId,
            )
            .where((movement) {
              if (query.isEmpty) return true;
              final category = categoryById(
                widget.categories,
                movement.categoryId,
              );
              return movement.note.toLowerCase().contains(query) ||
                  category.name.toLowerCase().contains(query);
            })
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final grouped = <DateTime, List<Movement>>{};
    for (final movement in filtered) {
      final day = DateTime(
        movement.date.year,
        movement.date.month,
        movement.date.day,
      );
      grouped.putIfAbsent(day, () => []).add(movement);
    }
    final filterCategory = widget.categoryFilterId == null
        ? null
        : categoryById(widget.categories, widget.categoryFilterId!);

    return ListView(
      padding: kpPagePadding,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Transacciones', style: KpText.title)),
            PeriodSelector(
              period: widget.period,
              onChanged: widget.onPeriodChanged,
            ),
          ],
        ),
        const SizedBox(height: KpSpace.x2),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Buscar',
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        if (filterCategory != null) ...[
          const SizedBox(height: KpSpace.x2),
          Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              avatar: Icon(
                iconForKey(filterCategory.iconKey),
                color: filterCategory.color,
                size: 18,
              ),
              label: Text(filterCategory.name),
              onDeleted: widget.onClearFilter,
            ),
          ),
        ],
        const SizedBox(height: KpSpace.x3),
        if (filtered.isEmpty)
          const _EmptyTransactions()
        else
          ...grouped.entries.map((entry) {
            final subtotal = entry.value.fold<double>(
              0,
              (sum, movement) => sum + signedAmount(movement),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: KpSpace.x2,
                    bottom: KpSpace.x1,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatDayTitle(entry.key),
                          style: KpText.bodyStrong,
                        ),
                      ),
                      Text(
                        '${subtotal >= 0 ? '+' : '-'} ${formatMoney(widget.settings.currencySymbol, subtotal)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: subtotal >= 0
                              ? KpColors.success
                              : KpColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                ...entry.value.map((movement) {
                  final category = categoryById(
                    widget.categories,
                    movement.categoryId,
                  );
                  return Dismissible(
                    key: ValueKey(movement.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirmDelete(movement),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: KpSpace.x3),
                      margin: const EdgeInsets.only(bottom: KpSpace.x1),
                      decoration: BoxDecoration(
                        color: KpColors.danger,
                        borderRadius: BorderRadius.circular(KpRadius.md),
                      ),
                      child: const Icon(
                        Icons.delete_rounded,
                        color: Colors.white,
                      ),
                    ),
                    child: _TransactionTile(
                      movement: movement,
                      category: category,
                      symbol: widget.settings.currencySymbol,
                      onTap: () => widget.onEdit(movement),
                    ),
                  );
                }),
              ],
            );
          }),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.movement,
    required this.category,
    required this.symbol,
    required this.onTap,
  });

  final Movement movement;
  final CategoryItem category;
  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = movement.type == MovementType.income;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KpRadius.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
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
                  const SizedBox(height: 4),
                  Text(
                    movement.note.isEmpty
                        ? formatShortDate(movement.date)
                        : movement.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KpText.label,
                  ),
                ],
              ),
            ),
            Text(
              '${isIncome ? '+' : '-'} ${formatMoney(symbol, movement.amount)}',
              style: TextStyle(
                color: isIncome ? KpColors.success : KpColors.danger,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KpSpace.x4),
      decoration: kpSurface(color: KpColors.surfaceVariant),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_rounded, size: 48, color: KpColors.subtle),
          SizedBox(height: KpSpace.x2),
          Text('Sin movimientos en este periodo', style: KpText.bodyStrong),
          SizedBox(height: KpSpace.x1),
          Text(
            'Usa Registrar para crear tu primer gasto o ingreso.',
            textAlign: TextAlign.center,
            style: KpText.secondary,
          ),
        ],
      ),
    );
  }
}
