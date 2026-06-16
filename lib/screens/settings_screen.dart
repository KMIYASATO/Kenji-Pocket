import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/category_badge.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.categories,
    required this.onSettingsChanged,
    required this.onCategoriesChanged,
  });

  final AppSettings settings;
  final List<CategoryItem> categories;
  final ValueChanged<AppSettings> onSettingsChanged;
  final ValueChanged<List<CategoryItem>> onCategoriesChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;
  late List<CategoryItem> _categories;
  late final TextEditingController _currencyController;
  late final TextEditingController _accountController;
  late final TextEditingController _balanceController;

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
    _categories = List<CategoryItem>.of(widget.categories);
    _currencyController = TextEditingController(text: _settings.currencySymbol);
    _accountController = TextEditingController(text: _settings.accountName);
    _balanceController = TextEditingController(
      text: _settings.initialBalance.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _currencyController.dispose();
    _accountController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final updated = _settings.copyWith(
      currencySymbol: _currencyController.text.trim().isEmpty
          ? 'S/'
          : _currencyController.text.trim(),
      accountName: _accountController.text.trim().isEmpty
          ? 'Mi efectivo'
          : _accountController.text.trim(),
      initialBalance:
          double.tryParse(_balanceController.text.replaceAll(',', '.')) ?? 0,
    );
    setState(() => _settings = updated);
    widget.onSettingsChanged(updated);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuración guardada en este dispositivo.'),
      ),
    );
  }

  void _toggleCategory(CategoryItem category, bool visible) {
    final updated = _categories
        .map(
          (item) =>
              item.id == category.id ? item.copyWith(visible: visible) : item,
        )
        .toList();
    setState(() => _categories = updated);
    widget.onCategoriesChanged(updated);
  }

  Future<void> _renameCategory(CategoryItem category) async {
    final controller = TextEditingController(text: category.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renombrar categoría'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName == null || newName.trim().isEmpty) return;
    final updated = _categories
        .map(
          (item) => item.id == category.id
              ? item.copyWith(name: newName.trim())
              : item,
        )
        .toList();
    setState(() => _categories = updated);
    widget.onCategoriesChanged(updated);
  }

  Future<void> _addCategory() async {
    final controller = TextEditingController();
    var type = MovementType.expense;
    var color = categoryPalette.first;
    var iconKey = customIconKeys.first;
    final result = await showDialog<CategoryItem>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nueva categoría'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 14),
                SegmentedButton<MovementType>(
                  segments: const [
                    ButtonSegment(
                      value: MovementType.expense,
                      label: Text('Gasto'),
                    ),
                    ButtonSegment(
                      value: MovementType.income,
                      label: Text('Ingreso'),
                    ),
                  ],
                  selected: {type},
                  onSelectionChanged: (selection) =>
                      setDialogState(() => type = selection.first),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Color',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categoryPalette.map((value) {
                    final selected = value == color;
                    return InkWell(
                      onTap: () => setDialogState(() => color = value),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Color(value),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(color: Colors.black, width: 3)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Icono',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: customIconKeys.map((key) {
                    final selected = key == iconKey;
                    return ChoiceChip(
                      selected: selected,
                      label: Icon(iconForKey(key), size: 20),
                      onSelected: (_) => setDialogState(() => iconKey = key),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                Navigator.pop(
                  context,
                  CategoryItem(
                    id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                    name: controller.text.trim(),
                    type: type,
                    iconKey: iconKey,
                    colorValue: color,
                    isPredefined: false,
                  ),
                );
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result == null) return;
    final updated = [..._categories, result];
    setState(() => _categories = updated);
    widget.onCategoriesChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
        children: [
          const Text(
            'Preferencias',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _currencyController,
            decoration: const InputDecoration(
              labelText: 'Símbolo de moneda',
              hintText: 'S/',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _accountController,
            decoration: const InputDecoration(
              labelText: 'Nombre de cuenta',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _balanceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Saldo inicial',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Guardar preferencias'),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Categorías',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
              TextButton.icon(
                onPressed: _addCategory,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Crear'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._categories.map(
            (category) => Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              child: ListTile(
                leading: CategoryBadge(
                  category: category,
                  size: 40,
                  opacity: category.visible ? 1 : 0.35,
                ),
                title: Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  category.type == MovementType.income ? 'Ingreso' : 'Gasto',
                ),
                onTap: () => _renameCategory(category),
                trailing: Switch(
                  value: category.visible,
                  onChanged: (value) => _toggleCategory(category, value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _InfoCard(
            title: 'Exportar / importar',
            text:
                'Preparado para respaldo local. No se conecta a servidores ni nube.',
            icon: Icons.ios_share_rounded,
          ),
          const SizedBox(height: 10),
          const _InfoCard(
            title: 'Acerca de',
            text:
                'Kenji Pocket MVP 1.0. Datos 100% locales en este dispositivo.',
            icon: Icons.info_outline_rounded,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.text,
    required this.icon,
  });

  final String title;
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2563EB)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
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
