// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:gasta_bien/app_state.dart';
import 'package:gasta_bien/main.dart';
import 'package:gasta_bien/screens/management_screens.dart';

void main() {
  testWidgets('la aplicación muestra el splash y luego la bienvenida', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GastaBienApp());

    expect(find.text('GASTA BIEN'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('Comenzar'), findsOneWidget);
  });

  testWidgets('gastos fijos y categorías se muestran al guardarlos', (
    WidgetTester tester,
  ) async {
    estado.gastosFijos.clear();
    estado.categorias.clear();

    await tester.pumpWidget(
      const MaterialApp(home: FixedExpensesScreen()),
    );
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nombre'), 'Renta');
    await tester.enterText(find.widgetWithText(TextField, 'Monto'), '850');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Renta'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: CategoriesScreen()),
    );
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Nombre'), 'Mascotas');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Mascotas'), findsOneWidget);
  });
}
