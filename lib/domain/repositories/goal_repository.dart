import '../models/goal.dart';

/// Repository interface for goals
/// This abstraction allows swapping SQLite for API later
abstract class GoalRepository {
  Future<String> createGoal(Goal goal);
  Future<Goal?> getGoalById(String id);
  Future<List<Goal>> getAllGoals({bool activeOnly = false});
  Future<void> updateGoal(Goal goal);
  Future<void> deleteGoal(String id);
}

