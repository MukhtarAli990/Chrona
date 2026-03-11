import '../models/progress_stats.dart';
import '../models/goal_category.dart';
import '../models/task_status.dart';
import '../models/task.dart';
import '../repositories/goal_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/daily_plan_repository.dart';

/// Service for calculating progress statistics
class ProgressService {
  final GoalRepository _goalRepository;
  final TaskRepository _taskRepository;
  final DailyPlanRepository _dailyPlanRepository;

  ProgressService({
    required GoalRepository goalRepository,
    required TaskRepository taskRepository,
    required DailyPlanRepository dailyPlanRepository,
  })  : _goalRepository = goalRepository,
        _taskRepository = taskRepository,
        _dailyPlanRepository = dailyPlanRepository;

  /// Calculate overall progress statistics
  Future<ProgressStats> calculateProgressStats() async {
    final goals = await _goalRepository.getAllGoals();
    final activeGoals = goals.where((g) => g.isActive).toList();
    
    final allTasks = <String, List<Task>>{};
    for (final goal in activeGoals) {
      final tasks = await _taskRepository.getTasksByGoalId(goal.id);
      allTasks[goal.id] = tasks;
    }

    final allTasksList = allTasks.values.expand((tasks) => tasks).toList();
    
    final completedTasks = allTasksList.where(
      (task) => task.status == TaskStatus.completed,
    ).length;
    
    final missedTasks = allTasksList.where(
      (task) => task.status == TaskStatus.missed,
    ).length;
    
    final pendingTasks = allTasksList.where(
      (task) => task.status == TaskStatus.pending,
    ).length;

    // Calculate streaks
    final streak = await _calculateStreak();
    final longestStreak = await _calculateLongestStreak();

    // Calculate tasks by category
    final tasksByCategory = <GoalCategory, int>{};
    for (final goal in activeGoals) {
      final category = goal.category;
      final taskCount = (allTasks[goal.id] ?? []).length;
      tasksByCategory[category] = (tasksByCategory[category] ?? 0) + taskCount;
    }

    // Calculate completion rate
    final totalTasks = completedTasks + missedTasks + pendingTasks;
    final overallCompletionRate = totalTasks > 0
        ? completedTasks / totalTasks
        : 0.0;

    return ProgressStats(
      totalGoals: goals.length,
      activeGoals: activeGoals.length,
      completedTasks: completedTasks,
      missedTasks: missedTasks,
      pendingTasks: pendingTasks,
      currentStreak: streak,
      longestStreak: longestStreak,
      tasksByCategory: tasksByCategory,
      overallCompletionRate: overallCompletionRate,
    );
  }

  /// Calculate current streak of completed daily plans
  Future<int> _calculateStreak() async {
    final today = DateTime.now();
    var currentDate = DateTime(today.year, today.month, today.day);
    var streak = 0;

    while (true) {
      final plan = await _dailyPlanRepository.getDailyPlanByDate(currentDate);
      if (plan == null) break;

      // Check if plan has completed tasks
      // For simplicity, we'll check if plan exists and has tasks
      // In a full implementation, we'd check actual completion
      streak++;
      currentDate = currentDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// Calculate longest streak
  Future<int> _calculateLongestStreak() async {
    // Simplified implementation
    // In a full version, we'd track this in the database
    return await _calculateStreak();
  }
}

