import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/database/database_helper.dart';
import '../../data/datasources/goal_local_datasource.dart';
import '../../data/datasources/milestone_local_datasource.dart';
import '../../data/datasources/task_local_datasource.dart';
import '../../data/datasources/daily_plan_local_datasource.dart';
import '../../data/datasources/energy_log_local_datasource.dart';
import '../../data/repositories/goal_repository_impl.dart';
import '../../data/repositories/milestone_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/daily_plan_repository_impl.dart';
import '../../data/repositories/energy_log_repository_impl.dart';
import '../../domain/repositories/goal_repository.dart';
import '../../domain/repositories/milestone_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/daily_plan_repository.dart';
import '../../domain/repositories/energy_log_repository.dart';
import '../../domain/services/goal_decomposition_service.dart';
import '../../domain/services/gemini_decomposition_service.dart';
import '../../domain/services/scheduling_service.dart';
import '../../domain/services/progress_service.dart';

// Database
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

// Data Sources
final goalLocalDataSourceProvider = Provider<GoalLocalDataSource>((ref) {
  return GoalLocalDataSource(ref.watch(databaseHelperProvider));
});

final milestoneLocalDataSourceProvider = Provider<MilestoneLocalDataSource>((ref) {
  return MilestoneLocalDataSource(ref.watch(databaseHelperProvider));
});

final taskLocalDataSourceProvider = Provider<TaskLocalDataSource>((ref) {
  return TaskLocalDataSource(ref.watch(databaseHelperProvider));
});

final dailyPlanLocalDataSourceProvider = Provider<DailyPlanLocalDataSource>((ref) {
  return DailyPlanLocalDataSource(ref.watch(databaseHelperProvider));
});

final energyLogLocalDataSourceProvider = Provider<EnergyLogLocalDataSource>((ref) {
  return EnergyLogLocalDataSource(ref.watch(databaseHelperProvider));
});

// Repositories
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepositoryImpl(ref.watch(goalLocalDataSourceProvider));
});

final milestoneRepositoryProvider = Provider<MilestoneRepository>((ref) {
  return MilestoneRepositoryImpl(ref.watch(milestoneLocalDataSourceProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(ref.watch(taskLocalDataSourceProvider));
});

final dailyPlanRepositoryProvider = Provider<DailyPlanRepository>((ref) {
  return DailyPlanRepositoryImpl(ref.watch(dailyPlanLocalDataSourceProvider));
});

final energyLogRepositoryProvider = Provider<EnergyLogRepository>((ref) {
  return EnergyLogRepositoryImpl(ref.watch(energyLogLocalDataSourceProvider));
});

// Services
final geminiDecompositionServiceProvider = Provider<GeminiDecompositionService>((ref) {
  return GeminiDecompositionService();
});

final goalDecompositionServiceProvider = Provider<GoalDecompositionService>((ref) {
  return GoalDecompositionService(
    geminiService: ref.watch(geminiDecompositionServiceProvider),
  );
});

final schedulingServiceProvider = Provider<SchedulingService>((ref) {
  return SchedulingService(
    taskRepository: ref.watch(taskRepositoryProvider),
    goalRepository: ref.watch(goalRepositoryProvider),
  );
});

final progressServiceProvider = Provider<ProgressService>((ref) {
  return ProgressService(
    goalRepository: ref.watch(goalRepositoryProvider),
    taskRepository: ref.watch(taskRepositoryProvider),
    dailyPlanRepository: ref.watch(dailyPlanRepositoryProvider),
  );
});

