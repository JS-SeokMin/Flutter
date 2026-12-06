import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/settings_screen.dart';
import 'package:taskflow/core/user_preferences.dart';

class FakeUserPreferences implements UserPreferences {
  FakeUserPreferences(this.name);

  String? name;
  String? savedName;

  @override
  Future<String> readName() async => savedName ?? name ?? 'Estudiante';

  @override
  Future<void> saveName(String name) async {
    savedName = name;
  }
}

void main() {
  testWidgets('muestra el nombre inicial cuando no hay uno guardado', (
    tester,
  ) async {
    final preferences = FakeUserPreferences(null);
    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(preferences: preferences)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Estudiante'), findsOneWidget);
  });

  testWidgets('guarda y recupera el nombre al volver a abrir configuración', (
    tester,
  ) async {
    final preferences = FakeUserPreferences(null);
    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(preferences: preferences)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '  Ana  ');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(preferences.savedName, 'Ana');
    expect(find.text('Nombre guardado'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(preferences: preferences)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
  });
}
