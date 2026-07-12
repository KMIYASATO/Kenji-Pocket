import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_store.dart';
import 'models.dart';
import 'utils.dart';

class SupabaseAppStore implements PocketStore {
  SupabaseAppStore(this._client);

  final SupabaseClient _client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    return user.id;
  }

  @override
  Future<StoredData> load() async {
    final userId = _userId;
    final account = await _loadOrCreateAccount(userId);
    var categories = await _loadCategories(userId);
    if (categories.isEmpty) {
      await _createDefaultCategories(userId);
      categories = await _loadCategories(userId);
    }
    final movements = await _loadMovements(userId);

    return StoredData(
      movements: movements,
      categories: categories,
      settings: AppSettings(
        currencySymbol: account['currency_symbol'] as String? ?? 'S/',
        accountName: account['name'] as String? ?? 'Principal',
        initialBalance: (account['initial_balance'] as num?)?.toDouble() ?? 0,
      ),
    );
  }

  @override
  Future<void> save(StoredData data) async {
    final userId = _userId;
    final account = await _loadOrCreateAccount(userId);
    final accountId = account['id'] as String;

    await _client
        .from('accounts')
        .update({
          'name': data.settings.accountName,
          'currency_symbol': data.settings.currencySymbol,
          'initial_balance': data.settings.initialBalance,
        })
        .eq('id', accountId)
        .eq('user_id', userId);

    if (data.categories.isNotEmpty) {
      await _client
          .from('categories')
          .upsert(
            data.categories
                .map(
                  (category) => {
                    'id': category.id,
                    'user_id': userId,
                    'name': category.name,
                    'type': category.type.name,
                    'icon_key': category.iconKey,
                    'color_value': category.colorValue,
                    'visible': category.visible,
                    'is_predefined': category.isPredefined,
                  },
                )
                .toList(),
            onConflict: 'id',
          );
    }

    final remoteMovementRows =
        await _client.from('movements').select('id').eq('user_id', userId)
            as List<dynamic>;
    final localMovementIds = data.movements
        .map((movement) => movement.id)
        .toSet();
    for (final row in remoteMovementRows) {
      final remoteId = (row as Map<String, dynamic>)['id'] as String;
      if (!localMovementIds.contains(remoteId)) {
        await _client
            .from('movements')
            .delete()
            .eq('id', remoteId)
            .eq('user_id', userId);
      }
    }

    if (data.movements.isNotEmpty) {
      await _client
          .from('movements')
          .upsert(
            data.movements
                .map(
                  (movement) => {
                    'id': movement.id,
                    'user_id': userId,
                    'account_id': accountId,
                    'category_id': movement.categoryId,
                    'type': movement.type.name,
                    'amount': movement.amount,
                    'movement_date': formatDateOnly(movement.date),
                    'note': movement.note,
                  },
                )
                .toList(),
            onConflict: 'id',
          );
    }
  }

  Future<Map<String, dynamic>> _loadOrCreateAccount(String userId) async {
    final rows =
        await _client
                .from('accounts')
                .select()
                .eq('user_id', userId)
                .order('created_at')
                .limit(1)
            as List<dynamic>;
    if (rows.isNotEmpty) {
      final account = (rows.first as Map).cast<String, dynamic>();
      return account;
    }

    final account = await _client
        .from('accounts')
        .insert({
          'user_id': userId,
          'name': 'Principal',
          'currency_symbol': 'S/',
          'initial_balance': 0,
        })
        .select()
        .single();
    return account;
  }

  Future<List<CategoryItem>> _loadCategories(String userId) async {
    final rows =
        await _client
                .from('categories')
                .select()
                .eq('user_id', userId)
                .order('created_at')
            as List<dynamic>;
    return rows.map((row) {
      final item = (row as Map).cast<String, dynamic>();
      return CategoryItem(
        id: item['id'] as String,
        name: item['name'] as String,
        type: movementTypeFromName(item['type'] as String),
        iconKey: item['icon_key'] as String? ?? 'more',
        colorValue: (item['color_value'] as num?)?.toInt() ?? 2565927,
        isPredefined: item['is_predefined'] as bool? ?? false,
        visible: item['visible'] as bool? ?? true,
      );
    }).toList();
  }

  Future<List<Movement>> _loadMovements(String userId) async {
    final rows =
        await _client
                .from('movements')
                .select()
                .eq('user_id', userId)
                .order('movement_date', ascending: false)
            as List<dynamic>;
    return rows.map((row) {
      final item = (row as Map).cast<String, dynamic>();
      final createdAt = _parseDateTime(item['created_at']) ?? DateTime.now();
      return Movement(
        id: item['id'] as String,
        type: movementTypeFromName(item['type'] as String),
        amount: (item['amount'] as num).toDouble(),
        categoryId: item['category_id'] as String,
        date: DateTime.parse(item['movement_date'] as String),
        note: item['note'] as String? ?? '',
        createdAt: createdAt,
        updatedAt: _parseDateTime(item['updated_at']) ?? createdAt,
      );
    }).toList();
  }

  Future<void> _createDefaultCategories(String userId) async {
    await _client
        .from('categories')
        .insert(
          defaultCategories
              .map(
                (category) => {
                  'user_id': userId,
                  'name': category.name,
                  'type': category.type.name,
                  'icon_key': category.iconKey,
                  'color_value': category.colorValue,
                  'visible': category.visible,
                  'is_predefined': category.isPredefined,
                },
              )
              .toList(),
        );
  }

  DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
