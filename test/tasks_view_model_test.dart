import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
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
}
