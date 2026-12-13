import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.items, {this.getTasksError});

  final List<Task> items;
  final Object? getTasksError;

  @override
  Future<List<Task>> getTasks() async {
    if (getTasksError case final error?) throw error;
    return List.of(items);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) items[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final id =
        items.fold<int>(0, (maxId, item) => item.id > maxId ? item.id : maxId) +
        1;
    final task = Task(
      id: id,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: 1,
    );
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async => save(task);

  @override
  Future<void> deleteTask(int id) async =>
      items.removeWhere((task) => task.id == id);
}
