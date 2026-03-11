import '../../domain/models/daily_plan.dart';
import '../../domain/repositories/daily_plan_repository.dart';
import '../datasources/daily_plan_local_datasource.dart';

/// Implementation of DailyPlanRepository using SQLite
class DailyPlanRepositoryImpl implements DailyPlanRepository {
  final DailyPlanLocalDataSource _dataSource;

  DailyPlanRepositoryImpl(this._dataSource);

  @override
  Future<String> createDailyPlan(DailyPlan plan) async {
    return await _dataSource.createDailyPlan(plan);
  }

  @override
  Future<DailyPlan?> getDailyPlanByDate(DateTime date) async {
    return await _dataSource.getDailyPlanByDate(date);
  }

  @override
  Future<List<DailyPlan>> getDailyPlans(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _dataSource.getDailyPlans(startDate, endDate);
  }

  @override
  Future<void> updateDailyPlan(DailyPlan plan) async {
    return await _dataSource.updateDailyPlan(plan);
  }

  @override
  Future<void> deleteDailyPlan(String id) async {
    return await _dataSource.deleteDailyPlan(id);
  }
}

