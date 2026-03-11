import '../models/goal.dart';
import '../models/goal_category.dart';
import '../models/milestone.dart';
import '../models/task.dart';
import '../models/energy_level.dart';
import 'gemini_decomposition_service.dart';
import 'package:uuid/uuid.dart';

/// Service for automatically decomposing goals into milestones and tasks
/// Uses Gemini AI when available, falls back to simple rule-based generation
class GoalDecompositionService {
  final _uuid = const Uuid();
  final GeminiDecompositionService? _geminiService;

  GoalDecompositionService({GeminiDecompositionService? geminiService})
      : _geminiService = geminiService;

  /// Generate milestones and tasks for a goal
  /// Tries Gemini AI first, falls back to rule-based generation
  Future<DecompositionResult> generateMilestonesAndTasks(Goal goal) async {
    // Try Gemini AI first if available
    final geminiService = _geminiService;
    if (geminiService != null) {
      try {
        print('🤖 [Chrona] Attempting to generate with Gemini AI...');
        print('🤖 [Chrona] Goal: ${goal.title}');
        final result = await geminiService.generateWithGemini(goal);
        print('✅ [Chrona] Gemini AI generation successful!');
        print('✅ [Chrona] Generated ${result.milestones.length} milestones and ${result.tasks.length} tasks');
        return result;
      } catch (e, stackTrace) {
        // Fall back to rule-based if Gemini fails
        print('❌ [Chrona] Gemini generation failed: $e');
        print('❌ [Chrona] Stack trace: $stackTrace');
        print('⚠️ [Chrona] Falling back to rule-based generation...');
      }
    } else {
      print('⚠️ [Chrona] Gemini service not available, using rule-based generation');
    }

    // Fallback to rule-based generation
    final milestones = generateMilestones(goal);
    final allTasks = <Task>[];

    for (final milestone in milestones) {
      final tasks = generateTasksForMilestone(
        milestone,
        goal,
        milestones.length,
      );
      allTasks.addAll(tasks);
    }

    return DecompositionResult(
      milestones: milestones,
      tasks: allTasks,
    );
  }

  /// Generate milestones for a goal based on deadline
  /// Creates weekly milestones or phase-based milestones depending on duration
  List<Milestone> generateMilestones(Goal goal) {
    final now = DateTime.now();
    final deadline = goal.deadline;
    final duration = deadline.difference(now).inDays;

    final milestones = <Milestone>[];
    final nowDate = DateTime(now.year, now.month, now.day);

    if (duration <= 7) {
      // Short-term: daily milestones
      for (int i = 1; i <= duration; i++) {
        final targetDate = nowDate.add(Duration(days: i));
        milestones.add(
          Milestone(
            id: _uuid.v4(),
            goalId: goal.id,
            title: 'Day $i',
            targetDate: targetDate,
            order: i,
            createdAt: now,
          ),
        );
      }
    } else if (duration <= 30) {
      // Medium-term: weekly milestones
      final weeks = (duration / 7).ceil();
      for (int i = 1; i <= weeks; i++) {
        final targetDate = nowDate.add(Duration(days: i * 7));
        milestones.add(
          Milestone(
            id: _uuid.v4(),
            goalId: goal.id,
            title: 'Week $i',
            targetDate: targetDate,
            order: i,
            createdAt: now,
          ),
        );
      }
    } else {
      // Long-term: monthly or phase-based milestones
      final months = (duration / 30).ceil();
      for (int i = 1; i <= months; i++) {
        final targetDate = nowDate.add(Duration(days: i * 30));
        milestones.add(
          Milestone(
            id: _uuid.v4(),
            goalId: goal.id,
            title: 'Phase $i',
            targetDate: targetDate,
            order: i,
            createdAt: now,
          ),
        );
      }
    }

    return milestones;
  }

  /// Generate tasks for a milestone based on goal category and milestone order
  List<Task> generateTasksForMilestone(
    Milestone milestone,
    Goal goal,
    int totalMilestones,
  ) {
    final tasks = <Task>[];
    final now = DateTime.now();

    // Task generation logic based on goal category
    final taskCount = _getTaskCountForMilestone(goal.category, totalMilestones);
    final tasksPerMilestone = (taskCount / totalMilestones).ceil();

    for (int i = 0; i < tasksPerMilestone; i++) {
      final (duration, energy) = _getTaskSpecs(goal.category, milestone.order);
      
      tasks.add(
        Task(
          id: _uuid.v4(),
          milestoneId: milestone.id,
          goalId: goal.id,
          title: _generateTaskTitle(goal, milestone.order, i + 1),
          estimatedDuration: duration,
          energyRequired: energy,
          order: i + 1,
          createdAt: now,
        ),
      );
    }

    // Add dependencies: each task depends on the previous one
    for (int i = 1; i < tasks.length; i++) {
      tasks[i] = tasks[i].copyWith(
        dependencyTaskId: tasks[i - 1].id,
      );
    }

    return tasks;
  }

  /// Get number of tasks based on category and total milestones
  int _getTaskCountForMilestone(GoalCategory category, int totalMilestones) {
    // Adjust task count based on category complexity
    switch (category) {
      case GoalCategory.health:
        return totalMilestones * 3; // 3 tasks per milestone
      case GoalCategory.career:
        return totalMilestones * 5; // 5 tasks per milestone
      case GoalCategory.finance:
        return totalMilestones * 4;
      case GoalCategory.learning:
        return totalMilestones * 4;
      case GoalCategory.personal:
        return totalMilestones * 3;
    }
  }

  /// Get task duration and energy requirement based on category
  (int duration, EnergyRequirement energy) _getTaskSpecs(
    GoalCategory category,
    int milestoneOrder,
  ) {
    // Early milestones: lighter tasks, later milestones: heavier tasks
    final isEarlyPhase = milestoneOrder <= 2;
    
    switch (category) {
      case GoalCategory.health:
        return isEarlyPhase
            ? (30, EnergyRequirement.low)
            : (60, EnergyRequirement.medium);
      case GoalCategory.career:
        return isEarlyPhase
            ? (45, EnergyRequirement.medium)
            : (90, EnergyRequirement.high);
      case GoalCategory.finance:
        return (30, EnergyRequirement.low);
      case GoalCategory.learning:
        return isEarlyPhase
            ? (45, EnergyRequirement.medium)
            : (60, EnergyRequirement.medium);
      case GoalCategory.personal:
        return (30, EnergyRequirement.low);
    }
  }

  /// Generate task title based on goal and milestone
  String _generateTaskTitle(Goal goal, int milestoneOrder, int taskOrder) {
    final category = goal.category.name;
    return '${category.capitalize()} task $milestoneOrder.$taskOrder';
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

/// Result of goal decomposition
class DecompositionResult {
  final List<Milestone> milestones;
  final List<Task> tasks;

  DecompositionResult({
    required this.milestones,
    required this.tasks,
  });
}

