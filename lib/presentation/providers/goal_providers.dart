import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/goal_category.dart';
import '../../domain/models/priority.dart';
import 'providers.dart';

class CreateGoalParams {
  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final Priority priority;
  final GoalCategory category;

  CreateGoalParams({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.priority,
    required this.category,
  });
}

/// Provider for all goals
final goalsProvider = FutureProvider<List<Goal>>((ref) async {
  final repository = ref.watch(goalRepositoryProvider);
  return await repository.getAllGoals(activeOnly: true);
});

/// Provider for a specific goal
final goalProvider = FutureProvider.family<Goal?, String>((ref, goalId) async {
  final repository = ref.watch(goalRepositoryProvider);
  return await repository.getGoalById(goalId);
});

/// Provider for creating a goal with automatic decomposition
final createGoalProvider = FutureProvider.family<String, CreateGoalParams>(
  (ref, params) async {
    final goalRepo = ref.watch(goalRepositoryProvider);
    final milestoneRepo = ref.watch(milestoneRepositoryProvider);
    final taskRepo = ref.watch(taskRepositoryProvider);
    final decompositionService = ref.watch(goalDecompositionServiceProvider);

    // Create goal
    final goal = Goal(
      id: params.id,
      title: params.title,
      description: params.description,
      deadline: params.deadline,
      priority: params.priority,
      category: params.category,
      createdAt: DateTime.now(),
    );

    await goalRepo.createGoal(goal);

    // Generate milestones and tasks using Gemini AI (with fallback)
    final result = await decompositionService.generateMilestonesAndTasks(goal);
    
    // Save milestones and create a map for scheduling tasks
    final milestoneMap = <String, DateTime>{};
    for (final milestone in result.milestones) {
      await milestoneRepo.createMilestone(milestone);
      // Store milestone target date for scheduling tasks
      milestoneMap[milestone.id] = milestone.targetDate;
    }

    // Save tasks and schedule them to their milestone's target date
    for (final task in result.tasks) {
      final milestoneTargetDate = milestoneMap[task.milestoneId];
      final scheduledTask = milestoneTargetDate != null
          ? task.copyWith(scheduledDate: milestoneTargetDate)
          : task;
      await taskRepo.createTask(scheduledTask);
    }

    // Invalidate goals list
    ref.invalidate(goalsProvider);

    return goal.id;
  },
);


