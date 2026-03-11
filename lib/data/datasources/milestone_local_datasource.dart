import '../../domain/models/milestone.dart';
import '../database/database_helper.dart';

/// Local data source for milestones (SQLite)
class MilestoneLocalDataSource {
  final DatabaseHelper _dbHelper;

  MilestoneLocalDataSource(this._dbHelper);

  Future<String> createMilestone(Milestone milestone) async {
    final db = await _dbHelper.database;
    final json = milestone.toJson();
    json['orderIndex'] = json['order'];
    json.remove('order');
    await db.insert('milestones', json);
    return milestone.id;
  }

  Future<Milestone?> getMilestoneById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'milestones',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    final json = Map<String, dynamic>.from(maps.first);
    json['order'] = json['orderIndex'];
    json.remove('orderIndex');
    return Milestone.fromJson(json);
  }

  Future<List<Milestone>> getMilestonesByGoalId(String goalId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'milestones',
      where: 'goalId = ?',
      whereArgs: [goalId],
      orderBy: 'orderIndex ASC',
    );

    return maps.map((map) {
      final json = Map<String, dynamic>.from(map);
      json['order'] = json['orderIndex'];
      json.remove('orderIndex');
      return Milestone.fromJson(json);
    }).toList();
  }

  Future<void> updateMilestone(Milestone milestone) async {
    final db = await _dbHelper.database;
    final json = milestone.toJson();
    json['orderIndex'] = json['order'];
    json.remove('order');
    await db.update(
      'milestones',
      json,
      where: 'id = ?',
      whereArgs: [milestone.id],
    );
  }

  Future<void> deleteMilestone(String id) async {
    final db = await _dbHelper.database;
    await db.delete('milestones', where: 'id = ?', whereArgs: [id]);
  }
}

