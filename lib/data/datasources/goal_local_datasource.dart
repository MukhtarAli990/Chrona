import '../../domain/models/goal.dart';
import '../database/database_helper.dart';

/// Local data source for goals (SQLite)
class GoalLocalDataSource {
  final DatabaseHelper _dbHelper;

  GoalLocalDataSource(this._dbHelper);

  Future<String> createGoal(Goal goal) async {
    final db = await _dbHelper.database;
    await db.insert('goals', goal.toJson());
    return goal.id;
  }

  Future<Goal?> getGoalById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Goal.fromJson(maps.first);
  }

  Future<List<Goal>> getAllGoals({bool activeOnly = false}) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'goals',
      where: activeOnly ? 'isActive = ?' : null,
      whereArgs: activeOnly ? [1] : null,
      orderBy: 'createdAt DESC',
    );

    return maps.map((map) => Goal.fromJson(map)).toList();
  }

  Future<void> updateGoal(Goal goal) async {
    final db = await _dbHelper.database;
    await db.update(
      'goals',
      goal.copyWith(updatedAt: DateTime.now()).toJson(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<void> deleteGoal(String id) async {
    final db = await _dbHelper.database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}

