# Kenji Pocket

MVP Flutter local-first para registrar gastos e ingresos personales en Android e iOS.

## Privacidad y Seguridad

- No usa backend, nube, login ni servicios pagos.
- Los datos se guardan localmente en el dispositivo con `shared_preferences`.
- No se leen archivos sensibles del equipo ni variables de entorno.
- Las dependencias usadas son gratuitas y públicas: Flutter, Dart, `shared_preferences`, Android SDK, OpenJDK y CocoaPods.

## Comandos

```sh
dart analyze
flutter test
flutter build apk --debug
flutter run
```

## Estado De Plataformas

- Android: toolchain configurado y APK debug generado correctamente.
- iOS: proyecto preparado, pero requiere Xcode completo instalado y configurado por macOS/Apple.

## Funcionalidad MVP

- Home/Categorías con saldo, selector mensual, dona de gastos y grilla de categorías.
- Nuevo/editar movimiento desde botón `+`.
- Transacciones con búsqueda, filtro por categoría, edición y eliminación.
- Cuentas con saldo histórico, saldo inicial y nombre editable.
- Resumen con ingresos, gastos, balance, barras de 6 meses y top de gastos.
- Configuración de moneda, cuenta y categorías personalizadas.
