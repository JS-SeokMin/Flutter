import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  Future<void> pumpTaskFlow(WidgetTester tester) {
    appRouter.go('/');
    return tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(LocalTaskRepository())..loadTasks(),
        child: const TaskFlowApp(),
      ),
    );
  }

  testWidgets('La lista abre el detalle y refleja los cambios de estado', (
    WidgetTester tester,
  ) async {
    await pumpTaskFlow(tester);
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Revisar el panel principal'), findsOneWidget);
    expect(find.text('Revisar el código'), findsOneWidget);
    expect(find.text('Prioridad: Alta').first, findsOneWidget);

    await tester.tap(find.text('Revisar el panel principal'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de tarea'), findsOneWidget);
    expect(find.text('ID: 1'), findsOneWidget);
    expect(
      find.text('Comprobar el resumen de tareas de TaskFlow'),
      findsOneWidget,
    );
    expect(find.text('Usuario: 1'), findsOneWidget);

    await tester.tap(find.text('Marcar como completada'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: completada'), findsOneWidget);
    expect(find.text('Marcar como pendiente'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Prioridad: Alta').first, findsOneWidget);

    await tester.tap(find.text('Preparar la evidencia'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: completada'), findsOneWidget);
    expect(find.text('Usuario: 1'), findsOneWidget);

    appRouter.go('/task/999');
    await tester.pumpAndSettle();

    expect(find.text('No se encontró esta tarea.'), findsOneWidget);
  });

  testWidgets('El formulario valida y devuelve un borrador válido', (
    WidgetTester tester,
  ) async {
    await pumpTaskFlow(tester);

    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un título.'), findsOneWidget);
    expect(find.text('Escribe una descripción.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'AB');
    await tester.enterText(find.byType(TextFormField).at(1), 'Descripción');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Usa al menos 3 caracteres.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Tarea válida');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Tarea válida'), findsOneWidget);
    expect(find.text('Tarea creada'), findsOneWidget);
  });
}
