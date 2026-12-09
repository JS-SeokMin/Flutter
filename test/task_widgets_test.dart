import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('formulario pide un título', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe un título.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('lista conecta los controles de búsqueda y pendientes', (
    tester,
  ) async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Preparar exposición',
          description: '',
          priority: 'Alta',
          isCompleted: false,
          userId: 3,
        ),
        const Task(
          id: 2,
          title: 'Entregar ensayo',
          description: '',
          priority: 'Media',
          isCompleted: true,
          userId: 3,
        ),
      ]),
    );
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'ensayo');
    await tester.pumpAndSettle();
    expect(find.text('Entregar ensayo'), findsOneWidget);
    expect(find.text('Preparar exposición'), findsNothing);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(
      find.text('No hay tareas que coincidan con los filtros.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Entregar ensayo'), findsOneWidget);
    expect(find.text('Preparar exposición'), findsOneWidget);
  });
}
