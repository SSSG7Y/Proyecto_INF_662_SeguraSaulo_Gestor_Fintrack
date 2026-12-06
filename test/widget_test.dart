import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_inf_662_gestor_productos/main.dart';

void main() {
  testWidgets('App carga correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('FinTrack — Iniciar sesión'), findsOneWidget);
  });
}