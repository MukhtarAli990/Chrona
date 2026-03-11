/// Milestone within a goal
class Milestone {
  final String id;
  final String goalId;
  final String title;
  final String? description;
  final DateTime targetDate;
  final int order;
  final DateTime createdAt;

  Milestone({
    required this.id,
    required this.goalId,
    required this.title,
    this.description,
    required this.targetDate,
    required this.order,
    required this.createdAt,
  });

  Milestone copyWith({
    String? id,
    String? goalId,
    String? title,
    String? description,
    DateTime? targetDate,
    int? order,
    DateTime? createdAt,
  }) {
    return Milestone(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDate: targetDate ?? this.targetDate,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'goalId': goalId,
      'title': title,
      'description': description,
      'targetDate': targetDate.toIso8601String(),
      'order': order,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id'] as String,
      goalId: json['goalId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      targetDate: DateTime.parse(json['targetDate'] as String),
      order: json['order'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

