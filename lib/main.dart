import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_store.dart';
import 'design_system.dart';
import 'models.dart';
import 'screens/accounts_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/summary_screen.dart';
import 'screens/transactions_screen.dart';
import 'supabase_app_store.dart';
import 'supabase_config.dart';
import 'utils.dart';
import 'widgets/movement_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
  }
  runApp(const KenjiPocketApp());
}

class KenjiPocketApp extends StatelessWidget {
  const KenjiPocketApp({super.key, this.allowLocalFallback = false});

  final bool allowLocalFallback;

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
      home: SupabaseConfig.isConfigured
          ? const AuthGate()
          : allowLocalFallback
          ? KenjiPocketHome(store: AppStore())
          : const SupabaseConfigurationErrorScreen(),
    );
  }
}

class SupabaseConfigurationErrorScreen extends StatelessWidget {
  const SupabaseConfigurationErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(KpSpace.x3),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    color: KpColors.danger,
                    size: 54,
                  ),
                  SizedBox(height: KpSpace.x2),
                  Text(
                    'No se pudo conectar con Supabase',
                    style: KpText.section,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: KpSpace.x1),
                  Text(
                    'Qué pasó: esta versión de la app se publicó sin la URL pública o la publishable key de Supabase.\nQué hacer: vuelve a publicar la app con la configuración de Supabase para que todos los datos viajen al servidor.',
                    style: KpText.secondary,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final SupabaseClient _client;
  StreamSubscription<AuthState>? _authSubscription;
  Session? _session;

  @override
  void initState() {
    super.initState();
    _client = Supabase.instance.client;
    _session = _client.auth.currentSession;
    _authSubscription = _client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      setState(() => _session = data.session);
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _signOut() async {
    await _client.auth.signOut();
    if (mounted) setState(() => _session = null);
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    if (session == null) {
      return AuthScreen(
        onAuthenticated: () =>
            setState(() => _session = _client.auth.currentSession),
      );
    }

    return KenjiPocketHome(
      key: ValueKey(session.user.id),
      store: SupabaseAppStore(_client),
      userEmail: session.user.email,
      onSignOut: _signOut,
    );
  }
}

class KenjiPocketHome extends StatefulWidget {
  const KenjiPocketHome({
    super.key,
    required this.store,
    this.userEmail,
    this.onSignOut,
  });

  final PocketStore store;
  final String? userEmail;
  final Future<void> Function()? onSignOut;

  @override
  State<KenjiPocketHome> createState() => _KenjiPocketHomeState();
}

class _KenjiPocketHomeState extends State<KenjiPocketHome> {
  var _data = StoredData(
    movements: const [],
    categories: List<CategoryItem>.of(defaultCategories),
    settings: const AppSettings(),
  );
  var _isLoading = true;
  String? _loadError;
  var _selectedIndex = 1;
  var _period = monthOnly(DateTime.now());
  String? _categoryFilterId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final loaded = await widget.store.load();
      if (!mounted) return;
      setState(() => _data = loaded);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = _friendlyDataError(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool> _save(StoredData data) async {
    final previous = _data;
    setState(() => _data = data);
    try {
      await widget.store.save(data);
      return true;
    } catch (error) {
      if (!mounted) return false;
      setState(() => _data = previous);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyDataError(error))));
      return false;
    }
  }

  String _friendlyDataError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('failed to fetch') ||
        text.contains('network') ||
        text.contains('socket') ||
        text.contains('timeout') ||
        text.contains('xmlhttprequest')) {
      return 'Qué pasó: la app no pudo conectarse con Supabase.\nQué hacer: revisa tu internet y vuelve a intentar. Si les pasa a varios usuarios, revisa que la URL pública de Supabase sea la correcta.';
    }
    if (text.contains('permission denied') ||
        text.contains('row-level security') ||
        text.contains('violates row-level security') ||
        text.contains('42501')) {
      return 'Qué pasó: Supabase bloqueó la operación por seguridad.\nQué hacer: revisa las políticas RLS para permitir que cada usuario lea y escriba solo sus propios datos.';
    }
    if (text.contains('foreign key') || text.contains('23503')) {
      return 'Qué pasó: el movimiento apunta a una cuenta o categoría que no pertenece a tu sesión.\nQué hacer: recarga la app e intenta registrar el movimiento nuevamente.';
    }
    if (text.contains('duplicate') || text.contains('23505')) {
      return 'Qué pasó: ya existe un registro con ese identificador.\nQué hacer: recarga la app e intenta nuevamente.';
    }
    if (text.contains('jwt') ||
        text.contains('unauthorized') ||
        text.contains('401')) {
      return 'Qué pasó: tu sesión venció o no es válida.\nQué hacer: cierra sesión e ingresa nuevamente.';
    }
    if (text.contains('500') || text.contains('503')) {
      return 'Qué pasó: Supabase tuvo un problema temporal.\nQué hacer: espera un momento y vuelve a intentar.';
    }
    return 'Qué pasó: no se pudo sincronizar la información con Supabase.\nQué hacer: intenta nuevamente. Si se repite, revisa la configuración de Supabase y las políticas RLS.';
  }

  Future<void> _upsertMovement(Movement movement) async {
    final index = _data.movements.indexWhere((item) => item.id == movement.id);
    final updated = List<Movement>.of(_data.movements);
    if (index == -1) {
      updated.add(movement);
    } else {
      updated[index] = movement;
    }
    final saved = await _save(_data.copyWith(movements: updated));
    if (!mounted) return;
    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            index == -1 ? 'Movimiento creado.' : 'Movimiento guardado.',
          ),
        ),
      );
    }
  }

  Future<void> _deleteMovement(String movementId) async {
    final saved = await _save(
      _data.copyWith(
        movements: _data.movements
            .where((movement) => movement.id != movementId)
            .toList(),
      ),
    );
    if (!mounted) return;
    if (saved) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Movimiento eliminado.')));
    }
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

    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kenji Pocket')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(KpSpace.x3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: KpColors.subtle,
                  size: 54,
                ),
                const SizedBox(height: KpSpace.x2),
                Text(_loadError!, style: KpText.section),
                const SizedBox(height: KpSpace.x2),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
                if (widget.onSignOut != null) ...[
                  const SizedBox(height: KpSpace.x1),
                  TextButton(
                    onPressed: widget.onSignOut,
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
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
          if (widget.onSignOut != null)
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout_rounded),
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
