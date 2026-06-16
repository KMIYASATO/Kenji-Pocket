import 'package:flutter/material.dart';

enum MovementType { expense, income }

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    required this.isPredefined,
    this.visible = true,
  });

  final String id;
  final String name;
  final MovementType type;
  final String iconKey;
  final int colorValue;
  final bool isPredefined;
  final bool visible;

  Color get color => Color(colorValue);

  CategoryItem copyWith({
    String? name,
    MovementType? type,
    String? iconKey,
    int? colorValue,
    bool? visible,
  }) {
    return CategoryItem(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isPredefined: isPredefined,
      visible: visible ?? this.visible,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'iconKey': iconKey,
    'colorValue': colorValue,
    'isPredefined': isPredefined,
    'visible': visible,
  };

  factory CategoryItem.fromJson(Map<String, Object?> json) {
    return CategoryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      type: movementTypeFromName(json['type'] as String),
      iconKey: json['iconKey'] as String,
      colorValue: json['colorValue'] as int,
      isPredefined: json['isPredefined'] as bool,
      visible: json['visible'] as bool? ?? true,
    );
  }
}

class Movement {
  const Movement({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.note = '',
  });

  final String id;
  final MovementType type;
  final double amount;
  final String categoryId;
  final DateTime date;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  Movement copyWith({
    MovementType? type,
    double? amount,
    String? categoryId,
    DateTime? date,
    String? note,
    DateTime? updatedAt,
  }) {
    return Movement(
      id: id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'amount': amount,
    'categoryId': categoryId,
    'date': date.toIso8601String(),
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Movement.fromJson(Map<String, Object?> json) {
    return Movement(
      id: json['id'] as String,
      type: movementTypeFromName(json['type'] as String),
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'] as String,
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class AppSettings {
  const AppSettings({
    this.currencySymbol = 'S/',
    this.accountName = 'Mi efectivo',
    this.initialBalance = 0,
  });

  final String currencySymbol;
  final String accountName;
  final double initialBalance;

  AppSettings copyWith({
    String? currencySymbol,
    String? accountName,
    double? initialBalance,
  }) {
    return AppSettings(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      accountName: accountName ?? this.accountName,
      initialBalance: initialBalance ?? this.initialBalance,
    );
  }

  Map<String, Object?> toJson() => {
    'currencySymbol': currencySymbol,
    'accountName': accountName,
    'initialBalance': initialBalance,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) {
    return AppSettings(
      currencySymbol: json['currencySymbol'] as String? ?? 'S/',
      accountName: json['accountName'] as String? ?? 'Mi efectivo',
      initialBalance: (json['initialBalance'] as num?)?.toDouble() ?? 0,
    );
  }
}

MovementType movementTypeFromName(String name) {
  return name == MovementType.income.name
      ? MovementType.income
      : MovementType.expense;
}

IconData iconForKey(String key) {
  return switch (key) {
    'restaurant' => Icons.restaurant_rounded,
    'game' => Icons.sports_esports_rounded,
    'transport' => Icons.directions_bus_rounded,
    'groceries' => Icons.shopping_basket_rounded,
    'health' => Icons.local_hospital_rounded,
    'family' => Icons.groups_rounded,
    'shopping' => Icons.shopping_bag_rounded,
    'home' => Icons.home_rounded,
    'gift' => Icons.card_giftcard_rounded,
    'pets' => Icons.pets_rounded,
    'money' => Icons.payments_rounded,
    'business' => Icons.business_center_rounded,
    'plus' => Icons.add_rounded,
    'car' => Icons.directions_car_rounded,
    'coffee' => Icons.local_cafe_rounded,
    'school' => Icons.school_rounded,
    'travel' => Icons.flight_rounded,
    _ => Icons.more_horiz_rounded,
  };
}

const defaultCategories = <CategoryItem>[
  CategoryItem(
    id: 'restaurants',
    name: 'Restaurantes',
    type: MovementType.expense,
    iconKey: 'restaurant',
    colorValue: 0xFFF97316,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'leisure',
    name: 'Tiempo libre',
    type: MovementType.expense,
    iconKey: 'game',
    colorValue: 0xFFEC4899,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'transport',
    name: 'Transporte',
    type: MovementType.expense,
    iconKey: 'transport',
    colorValue: 0xFFF59E0B,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'groceries',
    name: 'Comestibles',
    type: MovementType.expense,
    iconKey: 'groceries',
    colorValue: 0xFF38BDF8,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'health',
    name: 'Salud',
    type: MovementType.expense,
    iconKey: 'health',
    colorValue: 0xFF22C55E,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'family',
    name: 'Familia',
    type: MovementType.expense,
    iconKey: 'family',
    colorValue: 0xFFA78BFA,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'shopping',
    name: 'Compras',
    type: MovementType.expense,
    iconKey: 'shopping',
    colorValue: 0xFF14B8A6,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'housing',
    name: 'Casa',
    type: MovementType.expense,
    iconKey: 'home',
    colorValue: 0xFF64748B,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'gifts',
    name: 'Regalos',
    type: MovementType.expense,
    iconKey: 'gift',
    colorValue: 0xFFEF4444,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'pets',
    name: 'Mascotas',
    type: MovementType.expense,
    iconKey: 'pets',
    colorValue: 0xFF92400E,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'other_expense',
    name: 'Otros',
    type: MovementType.expense,
    iconKey: 'more',
    colorValue: 0xFF9CA3AF,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'salary',
    name: 'Sueldo',
    type: MovementType.income,
    iconKey: 'money',
    colorValue: 0xFF10B981,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'business',
    name: 'Negocio propio',
    type: MovementType.income,
    iconKey: 'business',
    colorValue: 0xFF059669,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'received_gifts',
    name: 'Regalos recibidos',
    type: MovementType.income,
    iconKey: 'gift',
    colorValue: 0xFF34D399,
    isPredefined: true,
  ),
  CategoryItem(
    id: 'other_income',
    name: 'Otros ingresos',
    type: MovementType.income,
    iconKey: 'plus',
    colorValue: 0xFF6EE7B7,
    isPredefined: true,
  ),
];

const categoryPalette = <int>[
  0xFFF97316,
  0xFFEC4899,
  0xFFF59E0B,
  0xFF38BDF8,
  0xFF22C55E,
  0xFFA78BFA,
  0xFF14B8A6,
  0xFF64748B,
  0xFFEF4444,
  0xFF92400E,
  0xFF9CA3AF,
  0xFF10B981,
];

const customIconKeys = <String>[
  'restaurant',
  'shopping',
  'transport',
  'home',
  'money',
  'business',
  'coffee',
  'school',
  'travel',
  'pets',
  'plus',
  'more',
];
