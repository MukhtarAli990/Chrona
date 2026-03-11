import '../models/energy_log.dart';

/// Repository interface for energy logs
abstract class EnergyLogRepository {
  Future<String> createEnergyLog(EnergyLog log);
  Future<EnergyLog?> getEnergyLogByDate(DateTime date);
  Future<List<EnergyLog>> getEnergyLogs(DateTime startDate, DateTime endDate);
  Future<void> updateEnergyLog(EnergyLog log);
}

