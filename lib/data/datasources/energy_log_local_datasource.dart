import '../../domain/models/energy_log.dart';
import '../database/database_helper.dart';

/// Local data source for energy logs (SQLite)
class EnergyLogLocalDataSource {
  final DatabaseHelper _dbHelper;

  EnergyLogLocalDataSource(this._dbHelper);

  Future<String> createEnergyLog(EnergyLog log) async {
    final db = await _dbHelper.database;
    await db.insert('energy_logs', log.toJson());
    return log.id;
  }

  Future<EnergyLog?> getEnergyLogByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];
    final maps = await db.query(
      'energy_logs',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'],
    );

    if (maps.isEmpty) return null;
    return EnergyLog.fromJson(maps.first);
  }

  Future<List<EnergyLog>> getEnergyLogs(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'energy_logs',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'date ASC',
    );

    return maps.map((map) => EnergyLog.fromJson(map)).toList();
  }

  Future<void> updateEnergyLog(EnergyLog log) async {
    final db = await _dbHelper.database;
    await db.update(
      'energy_logs',
      log.toJson(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }
}

