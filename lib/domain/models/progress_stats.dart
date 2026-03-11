import 'goal_category.dart';

/// Progress statistics for goals and overall
class ProgressStats {
  final int totalGoals;
  final int activeGoals;
  final int completedTasks;
  final int missedTasks;
  final int pendingTasks;
  final int currentStreak;
  final int longestStreak;
  final Map<GoalCategory, int> tasksByCategory;
  final double overallCompletionRate;

  ProgressStats({
    required this.totalGoals,
    required this.activeGoals,
    required this.completedTasks,
    required this.missedTasks,
    required this.pendingTasks,
    required this.currentStreak,
    required this.longestStreak,
    required this.tasksByCategory,
    required this.overallCompletionRate,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalGoals': totalGoals,
      'activeGoals': activeGoals,
      'completedTasks': completedTasks,
      'missedTasks': missedTasks,
      'pendingTasks': pendingTasks,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'tasksByCategory': tasksByCategory.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'overallCompletionRate': overallCompletionRate,
    };
  }

  factory ProgressStats.fromJson(Map<String, dynamic> json) {
    return ProgressStats(
      totalGoals: json['totalGoals'] as int,
      activeGoals: json['activeGoals'] as int,
      completedTasks: json['completedTasks'] as int,
      missedTasks: json['missedTasks'] as int,
      pendingTasks: json['pendingTasks'] as int,
      currentStreak: json['currentStreak'] as int,
      longestStreak: json['longestStreak'] as int,
      tasksByCategory: (json['tasksByCategory'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          GoalCategory.values.firstWhere((e) => e.name == key),
          value as int,
        ),
      ),
      overallCompletionRate: json['overallCompletionRate'] as double,
    );
  }
}

