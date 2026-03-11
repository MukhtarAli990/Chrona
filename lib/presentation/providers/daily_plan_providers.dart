import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/daily_plan.dart';
import '../../domain/models/energy_level.dart';
import '../../domain/models/energy_log.dart';
import '../../domain/models/task.dart';
import 'providers.dart';

/// Provider for daily plan with tasks
final dailyPlanProvider = FutureProvider.family<DailyPlanWithTasks?, DateTime>(
  (ref, date) async {
    final planRepo = ref.watch(dailyPlanRepositoryProvider);
    final taskRepo = ref.watch(taskRepositoryProvider);
    final energyLogRepo = ref.watch(energyLogRepositoryProvider);
    final schedulingService = ref.watch(schedulingServiceProvider);

    // Get or create energy log
    var energyLog = await energyLogRepo.getEnergyLogByDate(date);
    if (energyLog == null) {
      // Default to medium if not set
      energyLog = EnergyLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: date,
        level: EnergyLevel.medium,
        loggedAt: DateTime.now(),
      );
      await energyLogRepo.createEnergyLog(energyLog);
    }

    // Always regenerate daily plan to ensure tasks scheduled for this date are included
    // This ensures that when you select a date, you see all tasks scheduled for that date
    var plan = await schedulingService.generateDailyPlan(date, energyLog.level);
    
    // Check if plan already exists and update it, otherwise create new
    final existingPlan = await planRepo.getDailyPlanByDate(date);
    if (existingPlan != null) {
      await planRepo.updateDailyPlan(plan);
    } else {
      await planRepo.createDailyPlan(plan);
    }

    // Get tasks - filter out dummy/placeholder tasks
    final tasks = <Task>[];
    for (final taskId in plan.taskIds) {
      final task = await taskRepo.getTaskById(taskId);
      if (task != null && isRealTask(task)) {
        tasks.add(task);
      }
    }

    return DailyPlanWithTasks(plan: plan, tasks: tasks);
  },
);

/// Check if task is a real task (not a dummy/placeholder)
/// Filters out generic pattern-based task titles like "Health task 1.1"
bool isRealTask(Task task) {
  final title = task.title.toLowerCase().trim();
  
  // Pattern for dummy tasks: "category task X.Y" or similar generic patterns
  final dummyPatterns = [
    RegExp(r'^(health|career|finance|learning|personal)\s+task\s+\d+\.\d+$', caseSensitive: false),
    RegExp(r'^task\s+\d+\.\d+$', caseSensitive: false),
    RegExp(r'^.*\s+task\s+\d+$', caseSensitive: false),
  ];
  
  // Check if title matches any dummy pattern
  for (final pattern in dummyPatterns) {
    if (pattern.hasMatch(title)) {
      return false; // This is a dummy task
    }
  }
  
  // Real tasks should have meaningful titles (more than just category + "task")
  // Also check if description exists (real tasks often have descriptions)
  if (task.description != null && task.description!.isNotEmpty) {
    return true; // Has description, likely real
  }
  
  // If title is too short or too generic, might be dummy
  if (title.length < 10) {
    return false;
  }
  
  // Check if title contains actual action words (not just "task")
  final actionWords = ['create', 'build', 'learn', 'practice', 'complete', 'research', 
                       'design', 'write', 'read', 'study', 'plan', 'prepare', 'develop',
                       'setup', 'install', 'configure', 'implement', 'analyze', 'review'];
  final hasActionWord = actionWords.any((word) => title.contains(word));
  
  return hasActionWord || title.length > 15; // Real tasks are usually more descriptive
}
