import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  Future<void> pumpTaskFlow(WidgetTester tester) {
    return tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(LocalTaskRepository()),
        child: const TaskFlowApp(),
      ),
    );
  }

  testWidgets('La lista abre el detalle y refleja los cambios de estado', (
    WidgetTester tester,
  ) async {
    await pumpTaskFlow(tester);

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Revisar el panel principal'), findsOneWidget);
    expect(find.text('Revisar el código'), findsOneWidget);
    expect(
      find.text('Prioridad: Alta · Estado: pendiente').first,
      findsOneWidget,
    );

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

    expect(find.text('Prioridad: Alta · Estado: completada'), findsOneWidget);

    await tester.tap(find.text('Preparar la evidencia'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: completada'), findsOneWidget);
    expect(find.text('Usuario: 1'), findsOneWidget);

    appRouter.go('/task/999');
    await tester.pumpAndSettle();

    expect(find.text('No se encontró esta tarea.'), findsOneWidget);
  });
}
