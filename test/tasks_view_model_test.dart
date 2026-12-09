import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('registra el error cuando falla la carga', () async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        getTasksError: const TaskFailure('No se pudieron cargar las tareas.'),
      ),
    );

    await model.loadTasks();

    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, 'No se pudieron cargar las tareas.');
  });

  test(
    'filtra por título y por tareas pendientes, y permite limpiar',
    () async {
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

      model.setQuery('ENSAYO');
      expect(model.filteredTasks.map((task) => task.id), [2]);

      model.setOnlyPending(true);
      expect(model.filteredTasks, isEmpty);

      model.clearFilters();
      expect(model.filteredTasks.map((task) => task.id), [1, 2]);
    },
  );
}
