import '../models/task.dart';
import '../models/task_status.dart';
import '../models/daily_plan.dart';
import '../models/energy_level.dart';
import '../models/goal.dart';
import '../repositories/task_repository.dart';
import '../repositories/goal_repository.dart';
import 'package:uuid/uuid.dart';

/// Service for dynamic scheduling of tasks
class SchedulingService {
  final TaskRepository _taskRepository;
  final GoalRepository _goalRepository;
  final _uuid = const Uuid();

  SchedulingService({
    required TaskRepository taskRepository,
    required GoalRepository goalRepository,
  })  : _taskRepository = taskRepository,
        _goalRepository = goalRepository;

  /// Generate daily plan for a specific date
  /// This is the core scheduling algorithm
  Future<DailyPlan> generateDailyPlan(
    DateTime date,
    EnergyLevel energyLevel,
  ) async {
    final now = DateTime.now();
    final dateOnly = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final isToday = dateOnly.year == today.year &&
        dateOnly.month == today.month &&
        dateOnly.day == today.day;

    // Get tasks scheduled for this specific date - these should ALWAYS be included
    final scheduledTasks = await _taskRepository.getTasksByScheduledDate(dateOnly);
    
    // Combine scheduled tasks for this date
    final dateFilteredTasks = <Task>[];
    // Always include tasks scheduled for this date (even if they don't meet other criteria)
    dateFilteredTasks.addAll(scheduledTasks);
    
    // Only add unscheduled tasks if viewing TODAY (for dynamic scheduling)
    // For future dates, only show tasks explicitly scheduled for that date
    if (isToday) {
      // Get all pending tasks (including unscheduled ones)
      final allPendingTasks = await _taskRepository.getPendingTasks();
      
      // Filter unscheduled tasks (tasks without a scheduledDate)
      final unscheduledTasks = allPendingTasks.where((task) => task.scheduledDate == null).toList();
      
      // Add unscheduled tasks (for dynamic scheduling)
      for (final task in unscheduledTasks) {
        if (!dateFilteredTasks.any((t) => t.id == task.id)) {
          dateFilteredTasks.add(task);
        }
      }
    }

    // Filter tasks that can be scheduled (no unmet dependencies)
    final schedulableTasks = await _filterSchedulableTasks(dateFilteredTasks);

    // Get active goals for balancing
    final activeGoals = await _goalRepository.getAllGoals(activeOnly: true);

    // Apply scheduling rules
    final selectedTasks = _selectTasksForDay(
      schedulableTasks,
      activeGoals,
      energyLevel,
      dateOnly,
      isToday,
    );

    // Update scheduledDate for tasks that don't have one (only for today's unscheduled tasks)
    if (isToday) {
      for (final task in selectedTasks) {
        if (task.scheduledDate == null) {
          await _taskRepository.updateTask(
            task.copyWith(scheduledDate: dateOnly),
          );
        }
      }
    }

    // Calculate total time
    final totalMinutes = selectedTasks.fold<int>(
      0,
      (sum, task) => sum + task.estimatedDuration,
    );

    return DailyPlan(
      id: _uuid.v4(),
      date: dateOnly,
      energyLevel: energyLevel,
      taskIds: selectedTasks.map((t) => t.id).toList(),
      totalEstimatedMinutes: totalMinutes,
      createdAt: now,
    );
  }

  /// Filter tasks that can be scheduled (dependencies are met)
  Future<List<Task>> _filterSchedulableTasks(List<Task> tasks) async {
    final schedulable = <Task>[];

    for (final task in tasks) {
      if (task.dependencyTaskId == null) {
        schedulable.add(task);
      } else {
        // Check if dependency is completed
        final dependency = await _taskRepository.getTaskById(
          task.dependencyTaskId!,
        );
        if (dependency != null && dependency.status == TaskStatus.completed) {
          schedulable.add(task);
        }
      }
    }

    return schedulable;
  }

  /// Select tasks for the day based on scheduling rules
  List<Task> _selectTasksForDay(
    List<Task> schedulableTasks,
    List<Goal> activeGoals,
    EnergyLevel energyLevel,
    DateTime date,
    bool isToday,
  ) {
    if (schedulableTasks.isEmpty) return [];

    // Separate tasks scheduled for this date from unscheduled tasks
    final scheduledForDate = schedulableTasks.where((task) {
      if (task.scheduledDate == null) return false;
      return task.scheduledDate!.year == date.year &&
          task.scheduledDate!.month == date.month &&
          task.scheduledDate!.day == date.day;
    }).toList();
    
    // For future dates, only return tasks scheduled for that date
    if (!isToday) {
      return scheduledForDate;
    }
    
    final unscheduledTasks = schedulableTasks.where((task) => task.scheduledDate == null).toList();

    // Rule 1: Filter by energy level (only for unscheduled tasks)
    // Tasks scheduled for this date should always be included
    final energyFiltered = <Task>[];
    energyFiltered.addAll(scheduledForDate); // Always include scheduled tasks
    
    // Filter unscheduled tasks by energy level
    for (final task in unscheduledTasks) {
      if (task.energyRequired.weight <= energyLevel.maxEnergyRequirement.weight) {
        energyFiltered.add(task);
      }
    }

    // Rule 2: Prioritize by goal priority and task order
    if (activeGoals.isNotEmpty) {
      energyFiltered.sort((a, b) {
        final goalA = activeGoals.firstWhere(
          (g) => g.id == a.goalId,
          orElse: () => activeGoals.first, // Fallback if goal not found
        );
        final goalB = activeGoals.firstWhere(
          (g) => g.id == b.goalId,
          orElse: () => activeGoals.first, // Fallback if goal not found
        );

        // First sort by goal priority
        final priorityDiff = goalB.priority.weight - goalA.priority.weight;
        if (priorityDiff != 0) return priorityDiff;

        // Then by task order (earlier tasks first)
        return a.order.compareTo(b.order);
      });
    }

    // Rule 3: Balance across goal categories
    final selected = <Task>[];
    final categoryCounts = <String, int>{};
    
    // First, add all tasks scheduled for this date (they must be shown)
    for (final task in scheduledForDate) {
      selected.add(task);
      if (activeGoals.isNotEmpty) {
        final goal = activeGoals.firstWhere(
          (g) => g.id == task.goalId,
          orElse: () => activeGoals.first,
        );
        final categoryKey = goal.category.name;
        categoryCounts[categoryKey] = (categoryCounts[categoryKey] ?? 0) + 1;
      }
    }
    
    // Calculate limits based on remaining capacity
    final scheduledMinutes = selected.fold<int>(0, (sum, task) => sum + task.estimatedDuration);
    final remainingMinutes = 240 - scheduledMinutes; // 4 hours max per day
    final maxTasksPerCategory = activeGoals.isEmpty
        ? energyFiltered.length
        : (energyFiltered.length / activeGoals.length).ceil();
    var totalMinutes = scheduledMinutes;

    // Then add unscheduled tasks that fit within limits
    final unscheduledFiltered = energyFiltered.where((task) => 
      !scheduledForDate.any((t) => t.id == task.id)
    ).toList();
    
    for (final task in unscheduledFiltered) {
      if (activeGoals.isEmpty) continue;
      
      final goal = activeGoals.firstWhere(
        (g) => g.id == task.goalId,
        orElse: () => activeGoals.first,
      );
      
      final categoryKey = goal.category.name;

      // Check category balance
      final categoryCount = categoryCounts[categoryKey] ?? 0;
      if (categoryCount >= maxTasksPerCategory) continue;

      // Check time limit (only for unscheduled tasks)
      if (totalMinutes + task.estimatedDuration > 240) continue;

      selected.add(task);
      categoryCounts[categoryKey] = categoryCount + 1;
      totalMinutes += task.estimatedDuration;
    }

    return selected;
  }

  /// Reschedule missed tasks to future dates
  Future<void> rescheduleMissedTasks(DateTime fromDate) async {
    final missedTasks = await _taskRepository.getTasksByStatus(
      TaskStatus.missed,
    );

    // Reschedule missed tasks to the next available day
    for (final task in missedTasks) {
      // Find next suitable date (skip weekends if needed, or just next day)
      final nextDate = fromDate.add(const Duration(days: 1));
      
      // Update task to pending and schedule for next date
      await _taskRepository.updateTask(
        task.copyWith(
          status: TaskStatus.pending,
          scheduledDate: nextDate,
        ),
      );
    }
  }

  /// Reschedule when tasks are completed early
  /// Pull forward tasks from future days if there's capacity
  Future<void> optimizeScheduleAfterCompletion(
    DateTime date,
    EnergyLevel currentEnergy,
  ) async {
    // Get today's plan
    // This would be called after a task completion
    // For now, we'll regenerate the plan
    // In a full implementation, we'd check if we can pull forward tasks
  }

  /// Distribute tasks across remaining time for each goal
  /// Tasks are scheduled sequentially: Goal 1 tasks from today to Goal 1 deadline,
  /// Goal 2 tasks from Goal 1 deadline to Goal 2 deadline, etc.
  Future<void> distributeTasksByRemainingTime() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Get all active goals sorted by deadline (earliest first)
    final activeGoals = await _goalRepository.getAllGoals(activeOnly: true);
    activeGoals.sort((a, b) => a.deadline.compareTo(b.deadline));
    
    if (activeGoals.isEmpty) return;
    
    DateTime currentStartDate = today;
    
    for (final goal in activeGoals) {
      // Get all pending tasks for this goal (only pending, not completed or missed)
      final allTasks = await _taskRepository.getTasksByGoalId(goal.id);
      final pendingTasks = allTasks
          .where((task) => task.status == TaskStatus.pending)
          .toList();
      
      if (pendingTasks.isEmpty) {
        // Move to next goal's deadline if no tasks
        currentStartDate = goal.deadline;
        continue;
      }
      
      // Calculate the period for this goal
      final goalDeadline = DateTime(
        goal.deadline.year,
        goal.deadline.month,
        goal.deadline.day,
      );
      
      // Ensure start date is not after deadline
      final startDate = currentStartDate.isAfter(goalDeadline)
          ? goalDeadline
          : currentStartDate;
      
      // Calculate available days (including start and end date)
      final daysDiff = goalDeadline.difference(startDate).inDays;
      
      if (daysDiff < 0) {
        // Deadline has passed, schedule all tasks for today
        for (final task in pendingTasks) {
          await _taskRepository.updateTask(
            task.copyWith(scheduledDate: today),
          );
        }
        currentStartDate = goalDeadline;
        continue;
      }
      
      if (daysDiff == 0) {
        // Same day, schedule all tasks for today
        for (final task in pendingTasks) {
          await _taskRepository.updateTask(
            task.copyWith(scheduledDate: today),
          );
        }
        currentStartDate = goalDeadline.add(const Duration(days: 1));
        continue;
      }
      
      // Sort tasks by order to maintain sequence
      pendingTasks.sort((a, b) => a.order.compareTo(b.order));
      
      // Distribute tasks evenly across available days
      final totalDays = daysDiff + 1; // Include both start and end date
      final tasksPerDay = pendingTasks.length ~/ totalDays;
      final extraTasks = pendingTasks.length % totalDays;
      
      var taskIndex = 0;
      var currentDate = startDate;
      var dayIndex = 0;
      
      while (taskIndex < pendingTasks.length && 
             currentDate.isBefore(goalDeadline.add(const Duration(days: 1)))) {
        // Calculate how many tasks for this day
        // Distribute extra tasks across first few days
        final tasksForThisDay = tasksPerDay + (dayIndex < extraTasks ? 1 : 0);
        
        // Schedule tasks for this day
        for (var i = 0; i < tasksForThisDay && taskIndex < pendingTasks.length; i++) {
          await _taskRepository.updateTask(
            pendingTasks[taskIndex].copyWith(scheduledDate: currentDate),
          );
          taskIndex++;
        }
        
        // Move to next day
        currentDate = currentDate.add(const Duration(days: 1));
        dayIndex++;
      }
      
      // Update start date for next goal (day after this goal's deadline)
      currentStartDate = goalDeadline.add(const Duration(days: 1));
    }
  }
}

