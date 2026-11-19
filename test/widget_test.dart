import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/main.dart';

void main() {
  testWidgets('La lista abre el detalle correcto y maneja IDs inexistentes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskFlowApp());

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.byType(TaskCard), findsNWidgets(5));
    expect(find.text('Revisar el panel principal'), findsOneWidget);
    expect(find.text('Prioridad: Alta · Estado: pendiente'), findsWidgets);

    await tester.tap(find.text('Revisar el panel principal'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de tarea'), findsOneWidget);
    expect(find.text('ID: 1'), findsOneWidget);
    expect(
      find.text('Comprobar el resumen de tareas de TaskFlow'),
      findsOneWidget,
    );
    expect(find.text('Usuario: 1'), findsOneWidget);

    await tester.tap(find.text('Volver al listado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preparar la evidencia'));
    await tester.pumpAndSettle();

    expect(find.text('Estado: completada'), findsOneWidget);
    expect(find.text('Usuario: 1'), findsOneWidget);

    appRouter.go('/task/999');
    await tester.pumpAndSettle();

    expect(find.text('No se encontró esta tarea.'), findsOneWidget);
  });
}
