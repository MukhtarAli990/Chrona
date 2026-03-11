import 'goal_category.dart';
import 'priority.dart';

/// Main goal entity
class Goal {
  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final Priority priority;
  final GoalCategory category;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.priority,
    required this.category,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  Goal copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? deadline,
    Priority? priority,
    GoalCategory? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'priority': priority.name,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      deadline: DateTime.parse(json['deadline'] as String),
      priority: Priority.values.firstWhere(
        (e) => e.name == json['priority'],
      ),
      category: GoalCategory.values.firstWhere(
        (e) => e.name == json['category'],
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      isActive: (json['isActive'] as int? ?? 1) == 1,
    );
  }
}

