import '../../domain/models/daily_plan.dart';
import '../database/database_helper.dart';
import 'dart:convert';

/// Local data source for daily plans (SQLite)
class DailyPlanLocalDataSource {
  final DatabaseHelper _dbHelper;

  DailyPlanLocalDataSource(this._dbHelper);

  Future<String> createDailyPlan(DailyPlan plan) async {
    final db = await _dbHelper.database;
    final json = plan.toJson();
    json['taskIds'] = jsonEncode(json['taskIds']);
    await db.insert('daily_plans', json);
    return plan.id;
  }

  Future<DailyPlan?> getDailyPlanByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];
    final maps = await db.query(
      'daily_plans',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'],
    );

    if (maps.isEmpty) return null;
    final json = Map<String, dynamic>.from(maps.first);
    json['taskIds'] = jsonDecode(json['taskIds'] as String);
    return DailyPlan.fromJson(json);
  }

  Future<List<DailyPlan>> getDailyPlans(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'daily_plans',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date ASC',
    );

    return maps.map((map) {
      final json = Map<String, dynamic>.from(map);
      json['taskIds'] = jsonDecode(json['taskIds'] as String);
      return DailyPlan.fromJson(json);
    }).toList();
  }

  Future<void> updateDailyPlan(DailyPlan plan) async {
    final db = await _dbHelper.database;
    final json = plan.copyWith(updatedAt: DateTime.now()).toJson();
    json['taskIds'] = jsonEncode(json['taskIds']);
    await db.update(
      'daily_plans',
      json,
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  Future<void> deleteDailyPlan(String id) async {
    final db = await _dbHelper.database;
    await db.delete('daily_plans', where: 'id = ?', whereArgs: [id]);
  }
}

