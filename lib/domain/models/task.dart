import 'energy_level.dart';
import 'task_status.dart';

/// Atomic task that can be completed in one session
class Task {
  final String id;
  final String milestoneId;
  final String goalId;
  final String title;
  final String? description;
  final int estimatedDuration; // in minutes
  final EnergyRequirement energyRequired;
  final String? dependencyTaskId; // optional dependency
  final TaskStatus status;
  final DateTime? scheduledDate;
  final DateTime? completedAt;
  final int order;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.milestoneId,
    required this.goalId,
    required this.title,
    this.description,
    required this.estimatedDuration,
    required this.energyRequired,
    this.dependencyTaskId,
    this.status = TaskStatus.pending,
    this.scheduledDate,
    this.completedAt,
    required this.order,
    required this.createdAt,
  });

  Task copyWith({
    String? id,
    String? milestoneId,
    String? goalId,
    String? title,
    String? description,
    int? estimatedDuration,
    EnergyRequirement? energyRequired,
    String? dependencyTaskId,
    TaskStatus? status,
    DateTime? scheduledDate,
    DateTime? completedAt,
    int? order,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      milestoneId: milestoneId ?? this.milestoneId,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      energyRequired: energyRequired ?? this.energyRequired,
      dependencyTaskId: dependencyTaskId ?? this.dependencyTaskId,
      status: status ?? this.status,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedAt: completedAt ?? this.completedAt,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'milestoneId': milestoneId,
      'goalId': goalId,
      'title': title,
      'description': description,
      'estimatedDuration': estimatedDuration,
      'energyRequired': energyRequired.name,
      'dependencyTaskId': dependencyTaskId,
      'status': status.name,
      'scheduledDate': scheduledDate?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'order': order,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      milestoneId: json['milestoneId'] as String,
      goalId: json['goalId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      estimatedDuration: json['estimatedDuration'] as int,
      energyRequired: EnergyRequirement.values.firstWhere(
        (e) => e.name == json['energyRequired'],
      ),
      dependencyTaskId: json['dependencyTaskId'] as String?,
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
      ),
      scheduledDate: json['scheduledDate'] != null
          ? DateTime.parse(json['scheduledDate'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      order: json['order'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

