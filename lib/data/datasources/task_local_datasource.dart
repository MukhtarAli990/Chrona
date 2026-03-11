import '../../domain/models/task.dart';
import '../../domain/models/task_status.dart';
import '../database/database_helper.dart';

/// Local data source for tasks (SQLite)
class TaskLocalDataSource {
  final DatabaseHelper _dbHelper;

  TaskLocalDataSource(this._dbHelper);

  Future<String> createTask(Task task) async {
    final db = await _dbHelper.database;
    final json = task.toJson();
    json['orderIndex'] = json['order'];
    json.remove('order');
    await db.insert('tasks', json);
    return task.id;
  }

  Future<Task?> getTaskById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    final json = Map<String, dynamic>.from(maps.first);
    json['order'] = json['orderIndex'];
    json.remove('orderIndex');
    return Task.fromJson(json);
  }

  Future<List<Task>> getTasksByMilestoneId(String milestoneId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tasks',
      where: 'milestoneId = ?',
      whereArgs: [milestoneId],
      orderBy: 'orderIndex ASC',
    );

    return _mapTasks(maps);
  }

  Future<List<Task>> getTasksByGoalId(String goalId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tasks',
      where: 'goalId = ?',
      whereArgs: [goalId],
      orderBy: 'orderIndex ASC',
    );

    return _mapTasks(maps);
  }

  Future<List<Task>> getTasksByStatus(TaskStatus status) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tasks',
      where: 'status = ?',
      whereArgs: [status.name],
      orderBy: 'orderIndex ASC',
    );

    return _mapTasks(maps);
  }

  Future<List<Task>> getTasksByScheduledDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];
    final maps = await db.query(
      'tasks',
      where: 'scheduledDate LIKE ?',
      whereArgs: ['$dateStr%'],
      orderBy: 'orderIndex ASC',
    );

    return _mapTasks(maps);
  }

  Future<List<Task>> getPendingTasks() async {
    return getTasksByStatus(TaskStatus.pending);
  }

  Future<void> updateTask(Task task) async {
    final db = await _dbHelper.database;
    final json = task.toJson();
    json['orderIndex'] = json['order'];
    json.remove('order');
    await db.update(
      'tasks',
      json,
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(String id) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markTaskCompleted(String taskId, DateTime completedAt) async {
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      {
        'status': TaskStatus.completed.name,
        'completedAt': completedAt.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<void> markTaskMissed(String taskId) async {
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      {'status': TaskStatus.missed.name},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  List<Task> _mapTasks(List<Map<String, dynamic>> maps) {
    return maps.map((map) {
      final json = Map<String, dynamic>.from(map);
      json['order'] = json['orderIndex'];
      json.remove('orderIndex');
      return Task.fromJson(json);
    }).toList();
  }
}

