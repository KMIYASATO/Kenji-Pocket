import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kenji_pocket_app/main.dart';

void main() {
  testWidgets('Kenji Pocket renders main navigation', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const KenjiPocketApp(allowLocalFallback: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Kenji Pocket'), findsOneWidget);
    expect(find.text('Categorías'), findsWidgets);
    expect(find.text('Cuentas'), findsOneWidget);
    expect(find.text('Transacciones'), findsOneWidget);
    expect(find.text('Resumen'), findsOneWidget);
  });
}
