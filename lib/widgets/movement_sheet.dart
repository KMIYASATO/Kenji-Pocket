import 'package:flutter/material.dart';

import '../models.dart';
import '../utils.dart';
import 'category_badge.dart';

class MovementSheet extends StatefulWidget {
  const MovementSheet({
    super.key,
    required this.categories,
    required this.settings,
    required this.onSave,
    this.movement,
    this.onDelete,
  });

  final List<CategoryItem> categories;
  final AppSettings settings;
  final Movement? movement;
  final ValueChanged<Movement> onSave;
  final VoidCallback? onDelete;

  @override
  State<MovementSheet> createState() => _MovementSheetState();
}

class _MovementSheetState extends State<MovementSheet> {
  late MovementType _type;
  late DateTime _date;
  late String _categoryId;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final movement = widget.movement;
    _type = movement?.type ?? MovementType.expense;
    _date = movement?.date ?? DateTime.now();
    _amountController = TextEditingController(
      text: movement == null ? '' : movement.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: movement?.note ?? '');
    _categoryId = movement?.categoryId ?? _firstCategoryForType(_type).id;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  CategoryItem _firstCategoryForType(MovementType type) {
    return widget.categories.firstWhere(
      (category) => category.type == type,
      orElse: () =>
          defaultCategories.firstWhere((category) => category.type == type),
    );
  }

  void _changeType(MovementType type) {
    setState(() {
      _type = type;
      final selectedCategory = widget.categories
          .where((category) => category.id == _categoryId)
          .firstOrNull;
      if (selectedCategory?.type != type) {
        _categoryId = _firstCategoryForType(type).id;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto mayor a cero.')),
      );
      return;
    }
    final now = DateTime.now();
    final movement = widget.movement == null
        ? Movement(
            id: 'movement_${now.microsecondsSinceEpoch}',
            type: _type,
            amount: amount,
            categoryId: _categoryId,
            date: _date,
            note: _noteController.text.trim(),
            createdAt: now,
            updatedAt: now,
          )
        : widget.movement!.copyWith(
            type: _type,
            amount: amount,
            categoryId: _categoryId,
            date: _date,
            note: _noteController.text.trim(),
            updatedAt: now,
          );
    widget.onSave(movement);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: const Text(
          'Se eliminará solo del almacenamiento local de este dispositivo.',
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
    if (confirmed != true || widget.onDelete == null) return;
    widget.onDelete!();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.categories
        .where((category) => category.type == _type)
        .toList();
    final accent = _type == MovementType.income
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.movement == null
                        ? 'Nuevo movimiento'
                        : 'Editar movimiento',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (widget.onDelete != null)
                  IconButton(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<MovementType>(
              segments: const [
                ButtonSegment(
                  value: MovementType.expense,
                  label: Text('Gasto'),
                  icon: Icon(Icons.trending_down_rounded),
                ),
                ButtonSegment(
                  value: MovementType.income,
                  label: Text('Ingreso'),
                  icon: Icon(Icons.trending_up_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => _changeType(selection.first),
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  return states.contains(WidgetState.selected)
                      ? Colors.white
                      : accent;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  return states.contains(WidgetState.selected)
                      ? accent
                      : Colors.white;
                }),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _amountController,
              autofocus: widget.movement == null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                prefixText: '${widget.settings.currencySymbol} ',
                labelText: 'Monto',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: accent, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Categoría',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 10,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = category.id == _categoryId;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => setState(() => _categoryId = category.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? category.color.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      border: selected
                          ? Border.all(color: category.color)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CategoryBadge(category: category, size: 42),
                        const SizedBox(height: 6),
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: Text(formatShortDate(_date)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Nota opcional',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(18)),
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Guardar'),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
