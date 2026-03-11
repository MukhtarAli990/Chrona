import '../../domain/models/energy_log.dart';
import '../../domain/repositories/energy_log_repository.dart';
import '../datasources/energy_log_local_datasource.dart';

/// Implementation of EnergyLogRepository using SQLite
class EnergyLogRepositoryImpl implements EnergyLogRepository {
  final EnergyLogLocalDataSource _dataSource;

  EnergyLogRepositoryImpl(this._dataSource);

  @override
  Future<String> createEnergyLog(EnergyLog log) async {
    return await _dataSource.createEnergyLog(log);
  }

  @override
  Future<EnergyLog?> getEnergyLogByDate(DateTime date) async {
    return await _dataSource.getEnergyLogByDate(date);
  }

  @override
  Future<List<EnergyLog>> getEnergyLogs(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _dataSource.getEnergyLogs(startDate, endDate);
  }

  @override
  Future<void> updateEnergyLog(EnergyLog log) async {
    return await _dataSource.updateEnergyLog(log);
  }
}

