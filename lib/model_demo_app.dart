import 'dart:convert';

import 'package:flutter/material.dart';

import 'features/tasks/domain/task.dart';

void main() {
  runApp(const ModelDemoApp());
}

class ModelDemoApp extends StatelessWidget {
  const ModelDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const response = '''
    {
      "id": 7,
      "title": "Preparar exposición",
      "description": "Organizar diapositivas y practicar",
      "priority": "Alta",
      "isCompleted": false,
      "userId": 1
    }
    ''';

    final json = jsonDecode(response) as Map<String, dynamic>;
    final task = Task.fromJson(json);

    return MaterialApp(
      title: 'Demostración del modelo Task',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Demostración de Task')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tarea ${task.id}: ${task.title}'),
              const SizedBox(height: 12),
              Text('Prioridad: ${task.priority}'),
              const SizedBox(height: 12),
              Text('Pendiente: ${!task.isCompleted}'),
            ],
          ),
        ),
      ),
    );
  }
}
