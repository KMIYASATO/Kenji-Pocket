import 'package:flutter/material.dart';

import 'app_store.dart';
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
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          secondary: const Color(0xFF10B981),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1F2937),
          elevation: 0,
          centerTitle: false,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: Color(0xFF2563EB),
          unselectedItemColor: Color(0xFF94A3B8),
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: true,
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
  }

  Future<void> _deleteMovement(String movementId) async {
    await _save(
      _data.copyWith(
        movements: _data.movements
            .where((movement) => movement.id != movementId)
            .toList(),
      ),
    );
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
        title: const Text(
          'Kenji Pocket',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Configuración',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: SafeArea(child: _screen()),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openMovementSheet(),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            if (index != 2) _categoryFilterId = null;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Cuentas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.donut_large_outlined),
            activeIcon: Icon(Icons.donut_large_rounded),
            label: 'Categorías',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Transacciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart_rounded),
            label: 'Resumen',
          ),
        ],
      ),
    );
  }
}
