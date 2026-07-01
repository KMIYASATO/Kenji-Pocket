import 'package:flutter/material.dart';

import '../design_system.dart';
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
        ? KpColors.success
        : KpColors.danger;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: KpColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(KpRadius.xl)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          KpSpace.x3,
          KpSpace.x2,
          KpSpace.x3,
          KpSpace.x3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: KpColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: KpSpace.x3),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.movement == null
                        ? 'Nuevo movimiento'
                        : 'Editar movimiento',
                    style: KpText.title.copyWith(fontSize: 24),
                  ),
                ),
                if (widget.onDelete != null)
                  IconButton(
                    onPressed: _delete,
                    color: KpColors.danger,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
            const SizedBox(height: KpSpace.x2),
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
                      : KpColors.surface;
                }),
              ),
            ),
            const SizedBox(height: KpSpace.x3),
            TextField(
              controller: _amountController,
              autofocus: widget.movement == null,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
              ),
              decoration: InputDecoration(
                prefixText: '${widget.settings.currencySymbol} ',
                labelText: 'Monto',
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KpRadius.md),
                  borderSide: BorderSide(color: accent, width: 2),
                ),
              ),
            ),
            const SizedBox(height: KpSpace.x3),
            const KpSectionHeader(title: 'Categoría'),
            const SizedBox(height: KpSpace.x2),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: KpSpace.x1,
                crossAxisSpacing: KpSpace.x1,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = category.id == _categoryId;
                return InkWell(
                  borderRadius: BorderRadius.circular(KpRadius.md),
                  onTap: () => setState(() => _categoryId = category.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? category.color.withValues(alpha: 0.12)
                          : KpColors.surface,
                      borderRadius: BorderRadius.circular(KpRadius.md),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CategoryBadge(category: category, size: 42),
                        const SizedBox(height: KpSpace.x1),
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
            const SizedBox(height: KpSpace.x3),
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
            const SizedBox(height: KpSpace.x2),
            TextField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Nota opcional'),
            ),
            const SizedBox(height: KpSpace.x3),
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
