import 'package:flutter/material.dart';

import 'app_store.dart';
import 'design_system.dart';
import 'models.dart';
import 'screens/accounts_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/summary_screen.dart';
import 'screens/transactions_screen.dart';
import 'utils.dart';
import 'widgets/movement_sheet.dart';

void main() {
  runApp(const KenjiPocketApp());
}

class KenjiPocketApp extends StatelessWidget {
  const KenjiPocketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kenji Pocket',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: KpColors.canvas,
        colorScheme: const ColorScheme.light(
          primary: KpColors.primary,
          onPrimary: Colors.white,
          secondary: KpColors.success,
          surface: KpColors.surface,
          surfaceContainerHighest: KpColors.surfaceVariant,
          error: KpColors.danger,
          onSurface: KpColors.ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: KpColors.canvas,
          foregroundColor: KpColors.ink,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: KpColors.ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.3,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: KpColors.surface,
          elevation: 0,
          height: 72,
          indicatorColor: KpColors.primaryContainer,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? KpColors.primary : KpColors.subtle,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? KpColors.primary : KpColors.subtle,
            );
          }),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: KpColors.surfaceVariant,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: KpSpace.x2,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(KpRadius.md),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(KpRadius.md),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(KpRadius.md),
            borderSide: const BorderSide(color: KpColors.primary, width: 1.6),
          ),
          labelStyle: const TextStyle(color: KpColors.muted),
          hintStyle: const TextStyle(color: KpColors.subtle),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KpRadius.md),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: BorderSide.none,
            backgroundColor: KpColors.surfaceVariant,
            foregroundColor: KpColors.ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KpRadius.md),
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: KpColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KpRadius.md),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: KpColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KpRadius.lg),
          ),
        ),
      ),
      home: const KenjiPocketHome(),
    );
  }
}

class KenjiPocketHome extends StatefulWidget {
  const KenjiPocketHome({super.key});

  @override
  State<KenjiPocketHome> createState() => _KenjiPocketHomeState();
}

class _KenjiPocketHomeState extends State<KenjiPocketHome> {
  final _store = AppStore();
  var _data = StoredData(
    movements: const [],
    categories: List<CategoryItem>.of(defaultCategories),
    settings: const AppSettings(),
  );
  var _isLoading = true;
  var _selectedIndex = 1;
  var _period = monthOnly(DateTime.now());
  String? _categoryFilterId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await _store.load();
    if (!mounted) return;
    setState(() {
      _data = loaded;
      _isLoading = false;
    });
  }

  Future<void> _save(StoredData data) async {
    setState(() => _data = data);
    await _store.save(data);
  }

  Future<void> _upsertMovement(Movement movement) async {
    final index = _data.movements.indexWhere((item) => item.id == movement.id);
    final updated = List<Movement>.of(_data.movements);
    if (index == -1) {
      updated.add(movement);
    } else {
      updated[index] = movement;
    }
    await _save(_data.copyWith(movements: updated));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          index == -1 ? 'Movimiento creado.' : 'Movimiento guardado.',
        ),
      ),
    );
  }

  Future<void> _deleteMovement(String movementId) async {
    await _save(
      _data.copyWith(
        movements: _data.movements
            .where((movement) => movement.id != movementId)
            .toList(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Movimiento eliminado.')));
  }

  Future<void> _updateSettings(AppSettings settings) async {
    await _save(_data.copyWith(settings: settings));
  }

  Future<void> _updateCategories(List<CategoryItem> categories) async {
    await _save(_data.copyWith(categories: categories));
  }

  void _openTransactionsForCategory(String categoryId) {
    setState(() {
      _selectedIndex = 2;
      _categoryFilterId = categoryId;
    });
  }

  Future<void> _openMovementSheet([Movement? movement]) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MovementSheet(
        categories: _data.categories
            .where((category) => category.visible)
            .toList(),
        settings: _data.settings,
        movement: movement,
        onSave: _upsertMovement,
        onDelete: movement == null ? null : () => _deleteMovement(movement.id),
      ),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsScreen(
          settings: _data.settings,
          categories: _data.categories,
          onSettingsChanged: _updateSettings,
          onCategoriesChanged: _updateCategories,
        ),
      ),
    );
  }

  Widget _screen() {
    return switch (_selectedIndex) {
      0 => AccountsScreen(
        settings: _data.settings,
        movements: _data.movements,
        onSettingsChanged: _updateSettings,
      ),
      1 => CategoriesScreen(
        period: _period,
        settings: _data.settings,
        categories: _data.categories,
        movements: _data.movements,
        onPeriodChanged: (period) => setState(() => _period = period),
        onCategorySelected: _openTransactionsForCategory,
      ),
      2 => TransactionsScreen(
        period: _period,
        settings: _data.settings,
        categories: _data.categories,
        movements: _data.movements,
        categoryFilterId: _categoryFilterId,
        onPeriodChanged: (period) => setState(() => _period = period),
        onClearFilter: () => setState(() => _categoryFilterId = null),
        onEdit: _openMovementSheet,
        onDelete: _deleteMovement,
      ),
      _ => SummaryScreen(
        period: _period,
        settings: _data.settings,
        categories: _data.categories,
        movements: _data.movements,
        onPeriodChanged: (period) => setState(() => _period = period),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kenji Pocket'),
        actions: [
          IconButton(
            tooltip: 'Configuración',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: SafeArea(child: _screen()),
      floatingActionButton: _selectedIndex == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openMovementSheet(),
              backgroundColor: KpColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Registrar'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
            if (index != 2) _categoryFilterId = null;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Cuentas',
          ),
          NavigationDestination(
            icon: Icon(Icons.donut_large_outlined),
            label: 'Categorías',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Transacciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Resumen',
          ),
        ],
      ),
    );
  }
}
