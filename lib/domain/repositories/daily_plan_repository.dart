import '../models/daily_plan.dart';

/// Repository interface for daily plans
abstract class DailyPlanRepository {
  Future<String> createDailyPlan(DailyPlan plan);
  Future<DailyPlan?> getDailyPlanByDate(DateTime date);
  Future<List<DailyPlan>> getDailyPlans(DateTime startDate, DateTime endDate);
  Future<void> updateDailyPlan(DailyPlan plan);
  Future<void> deleteDailyPlan(String id);
}

