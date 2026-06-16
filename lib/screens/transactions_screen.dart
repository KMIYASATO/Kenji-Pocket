import 'package:flutter/material.dart';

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
        content: const Text(
          'Esta acción elimina el registro solo de este dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Transacciones',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            PeriodSelector(
              period: widget.period,
              onChanged: widget.onPeriodChanged,
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Buscar nota o categoría',
            filled: true,
            fillColor: const Color(0xFFF3F4F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (filterCategory != null) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              avatar: Icon(
                iconForKey(filterCategory.iconKey),
                color: filterCategory.color,
                size: 18,
              ),
              label: Text('Filtro: ${filterCategory.name}'),
              onDeleted: widget.onClearFilter,
            ),
          ),
        ],
        const SizedBox(height: 18),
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
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatDayTitle(entry.key),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      Text(
                        '${subtotal >= 0 ? '+' : '-'} ${formatMoney(widget.settings.currencySymbol, subtotal)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: subtotal >= 0
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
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
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        borderRadius: BorderRadius.circular(18),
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
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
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
                  const SizedBox(height: 3),
                  Text(
                    movement.note.isEmpty
                        ? formatShortDate(movement.date)
                        : movement.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${isIncome ? '+' : '-'} ${formatMoney(symbol, movement.amount)}',
              style: TextStyle(
                color: isIncome
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_rounded, size: 48, color: Color(0xFF94A3B8)),
          SizedBox(height: 12),
          Text(
            'Sin movimientos en este periodo',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 4),
          Text('Usa el botón + para registrar tu primer gasto o ingreso.'),
        ],
      ),
    );
  }
}
