class Task {
  Task({
    required this.id,
    required this.title,
    this.estimatedPomodoros = 1,
    this.completedPomodoros = 0,
    this.isDone = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String title;
  final int estimatedPomodoros;
  final int completedPomodoros;
  final bool isDone;
  final DateTime createdAt;

  Task copyWith({
    String? title,
    int? estimatedPomodoros,
    int? completedPomodoros,
    bool? isDone,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      estimatedPomodoros: estimatedPomodoros ?? this.estimatedPomodoros,
      completedPomodoros: completedPomodoros ?? this.completedPomodoros,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }

  double get progress {
    if (estimatedPomodoros == 0) return 0;
    return (completedPomodoros / estimatedPomodoros).clamp(0.0, 1.0);
  }
}

