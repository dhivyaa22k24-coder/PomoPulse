import 'package:flutter/foundation.dart';

import '../models/task.dart';

class TaskService extends ChangeNotifier {
  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Plan top priorities for today',
      estimatedPomodoros: 1,
      completedPomodoros: 1,
      isDone: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Task(
      id: '2',
      title: 'Deep work: design FocusFlow timer',
      estimatedPomodoros: 3,
      completedPomodoros: 1,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Task(
      id: '3',
      title: 'Review tasks and plan next break',
      estimatedPomodoros: 2,
      completedPomodoros: 0,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  int _nextId = 4;

  List<Task> get tasks => List.unmodifiable(_tasks);

  List<Task> get activeTasks =>
      _tasks.where((task) => !task.isDone).toList(growable: false);

  List<Task> get completedTasks =>
      _tasks.where((task) => task.isDone).toList(growable: false);

  int get completedCount => completedTasks.length;

  int get totalCount => _tasks.length;

  double get completionRate {
    if (_tasks.isEmpty) return 0;
    return completedCount / totalCount;
  }

  Task? get currentTask {
    for (final task in _tasks) {
      if (!task.isDone) return task;
    }
    return null;
  }

  void addTask(String title, {int estimatedPomodoros = 1}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _tasks.insert(
      0,
      Task(
        id: (_nextId++).toString(),
        title: trimmed,
        estimatedPomodoros: estimatedPomodoros.clamp(1, 8),
      ),
    );
    notifyListeners();
  }

  void toggleDone(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    final task = _tasks[index];
    _tasks[index] = task.copyWith(
      isDone: !task.isDone,
      completedPomodoros:
          !task.isDone ? task.estimatedPomodoros : task.completedPomodoros,
    );
    notifyListeners();
  }

  void incrementPomodoro(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    final task = _tasks[index];
    final next = (task.completedPomodoros + 1).clamp(0, task.estimatedPomodoros);
    _tasks[index] = task.copyWith(
      completedPomodoros: next,
      isDone: next >= task.estimatedPomodoros ? true : task.isDone,
    );
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }
}

