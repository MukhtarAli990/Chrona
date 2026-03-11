import 'energy_level.dart';
import 'task.dart';

/// Daily plan with scheduled tasks and energy level
class DailyPlan {
  final String id;
  final DateTime date;
  final EnergyLevel energyLevel;
  final List<String> taskIds; // ordered list of task IDs
  final int totalEstimatedMinutes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DailyPlan({
    required this.id,
    required this.date,
    required this.energyLevel,
    required this.taskIds,
    required this.totalEstimatedMinutes,
    required this.createdAt,
    this.updatedAt,
  });

  DailyPlan copyWith({
    String? id,
    DateTime? date,
    EnergyLevel? energyLevel,
    List<String>? taskIds,
    int? totalEstimatedMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyPlan(
      id: id ?? this.id,
      date: date ?? this.date,
      energyLevel: energyLevel ?? this.energyLevel,
      taskIds: taskIds ?? this.taskIds,
      totalEstimatedMinutes:
          totalEstimatedMinutes ?? this.totalEstimatedMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'energyLevel': energyLevel.name,
      'taskIds': taskIds,
      'totalEstimatedMinutes': totalEstimatedMinutes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory DailyPlan.fromJson(Map<String, dynamic> json) {
    return DailyPlan(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      energyLevel: EnergyLevel.values.firstWhere(
        (e) => e.name == json['energyLevel'],
      ),
      taskIds: List<String>.from(json['taskIds'] as List),
      totalEstimatedMinutes: json['totalEstimatedMinutes'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}

/// Extended daily plan with full task objects
class DailyPlanWithTasks {
  final DailyPlan plan;
  final List<Task> tasks;

  DailyPlanWithTasks({
    required this.plan,
    required this.tasks,
  });
}

