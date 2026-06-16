import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AppStore {
  static const _movementsKey = 'kenji_pocket_movements';
  static const _categoriesKey = 'kenji_pocket_categories';
  static const _settingsKey = 'kenji_pocket_settings';

  Future<StoredData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final movementsText = prefs.getString(_movementsKey);
    final categoriesText = prefs.getString(_categoriesKey);
    final settingsText = prefs.getString(_settingsKey);

    final movements = movementsText == null
        ? <Movement>[]
        : (jsonDecode(movementsText) as List<Object?>)
              .map(
                (item) =>
                    Movement.fromJson((item as Map).cast<String, Object?>()),
              )
              .toList();
    final categories = categoriesText == null
        ? List<CategoryItem>.of(defaultCategories)
        : (jsonDecode(categoriesText) as List<Object?>)
              .map(
                (item) => CategoryItem.fromJson(
                  (item as Map).cast<String, Object?>(),
                ),
              )
              .toList();
    final settings = settingsText == null
        ? const AppSettings()
        : AppSettings.fromJson(
            jsonDecode(settingsText) as Map<String, Object?>,
          );

    return StoredData(
      movements: movements,
      categories: categories,
      settings: settings,
    );
  }

  Future<void> save(StoredData data) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(
        _movementsKey,
        jsonEncode(
          data.movements.map((movement) => movement.toJson()).toList(),
        ),
      ),
      prefs.setString(
        _categoriesKey,
        jsonEncode(
          data.categories.map((category) => category.toJson()).toList(),
        ),
      ),
      prefs.setString(_settingsKey, jsonEncode(data.settings.toJson())),
    ]);
  }
}

class StoredData {
  const StoredData({
    required this.movements,
    required this.categories,
    required this.settings,
  });

  final List<Movement> movements;
  final List<CategoryItem> categories;
  final AppSettings settings;

  StoredData copyWith({
    List<Movement>? movements,
    List<CategoryItem>? categories,
    AppSettings? settings,
  }) {
    return StoredData(
      movements: movements ?? this.movements,
      categories: categories ?? this.categories,
      settings: settings ?? this.settings,
    );
  }
}
