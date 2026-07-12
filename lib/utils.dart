import 'dart:math';

import 'models.dart';

final _secureRandom = Random.secure();

const monthNames = <String>[
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

const shortMonthNames = <String>[
  'Ene',
  'Feb',
  'Mar',
  'Abr',
  'May',
  'Jun',
  'Jul',
  'Ago',
  'Sep',
  'Oct',
  'Nov',
  'Dic',
];

DateTime monthOnly(DateTime date) => DateTime(date.year, date.month);

DateTime addMonths(DateTime date, int delta) {
  return DateTime(date.year, date.month + delta);
}

bool isSameMonth(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month;
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String formatMonth(DateTime date) =>
    '${monthNames[date.month - 1]} ${date.year}';

String formatShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatDayTitle(DateTime date) {
  return '${date.day} de ${monthNames[date.month - 1]}';
}

String formatMoney(String symbol, double amount) {
  final fixed = amount.abs().toStringAsFixed(2);
  return '$symbol $fixed';
}

String formatDateOnly(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String newUuid() {
  final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

double signedAmount(Movement movement) {
  return movement.type == MovementType.income
      ? movement.amount
      : -movement.amount;
}

double totalBalance(List<Movement> movements, AppSettings settings) {
  return settings.initialBalance +
      movements.fold<double>(
        0,
        (sum, movement) => sum + signedAmount(movement),
      );
}

List<Movement> movementsForMonth(List<Movement> movements, DateTime period) {
  return movements
      .where((movement) => isSameMonth(movement.date, period))
      .toList();
}

double totalForType(List<Movement> movements, MovementType type) {
  return movements
      .where((movement) => movement.type == type)
      .fold<double>(0, (sum, movement) => sum + movement.amount);
}

CategoryItem categoryById(List<CategoryItem> categories, String id) {
  return categories.firstWhere(
    (category) => category.id == id,
    orElse: () => defaultCategories.firstWhere(
      (category) => category.id == 'other_expense',
    ),
  );
}
