import 'models.dart';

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
