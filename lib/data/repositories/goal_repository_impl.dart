import '../../domain/models/goal.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasources/goal_local_datasource.dart';

/// Implementation of GoalRepository using SQLite
class GoalRepositoryImpl implements GoalRepository {
  final GoalLocalDataSource _dataSource;

  GoalRepositoryImpl(this._dataSource);

  @override
  Future<String> createGoal(Goal goal) async {
    return await _dataSource.createGoal(goal);
  }

  @override
  Future<Goal?> getGoalById(String id) async {
    return await _dataSource.getGoalById(id);
  }

  @override
  Future<List<Goal>> getAllGoals({bool activeOnly = false}) async {
    return await _dataSource.getAllGoals(activeOnly: activeOnly);
  }

  @override
  Future<void> updateGoal(Goal goal) async {
    return await _dataSource.updateGoal(goal);
  }

  @override
  Future<void> deleteGoal(String id) async {
    return await _dataSource.deleteGoal(id);
  }
}

