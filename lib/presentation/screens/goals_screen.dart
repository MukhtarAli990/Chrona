import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/goal_category.dart';
import '../../domain/models/priority.dart';
import '../../domain/models/task.dart';
import '../../domain/models/task_status.dart';
import '../providers/goal_providers.dart';
import '../providers/providers.dart';
import 'goal_detail_screen.dart';
import 'create_goal_screen.dart';

/// Screen showing list of all goals
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: const Text(
          'Goals',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.schedule,
              color: Colors.white70,
              size: 24,
            ),
            tooltip: 'Reschedule Tasks',
            onPressed: () async {
              final schedulingService = ref.read(schedulingServiceProvider);
              try {
                await schedulingService.distributeTasksByRemainingTime();
                // Refresh all task providers
                final goals = await ref.read(goalRepositoryProvider).getAllGoals(activeOnly: true);
                for (final goal in goals) {
                  ref.refresh(allTasksForGoalProvider(goal.id));
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tasks rescheduled successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error rescheduling: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFE91E63),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateGoalScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: goalsAsync.when(
        data: (goals) {
          if (goals.isEmpty) {
            return _buildEmptyState(context);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: goals.length,
            itemBuilder: (context, index) {
              final goal = goals[index];
              return _buildGoalCard(context, ref, goal);
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFE91E63)),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.flag_outlined,
            size: 80,
            color: Colors.white38,
          ),
          const SizedBox(height: 24),
          const Text(
            'No goals yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create your first goal to get started',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CreateGoalScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Create Goal'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, WidgetRef ref, Goal goal) {
    final categoryColor = _getCategoryColor(goal.category);
    final tasksAsync = ref.watch(allTasksForGoalProvider(goal.id));
    final daysUntilDeadline = goal.deadline.difference(DateTime.now()).inDays;
    final isOverdue = daysUntilDeadline < 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white12,
          width: 0.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
          child: InkWell(
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => GoalDetailScreen(goalId: goal.id),
              ),
            );
            // Force refresh the tasks provider when returning from detail screen
            ref.refresh(allTasksForGoalProvider(goal.id));
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Category Icon
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: categoryColor,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          goal.category.displayName[0],
                          style: TextStyle(
                            color: categoryColor,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Title and Category
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: categoryColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  goal.category.displayName,
                                  style: TextStyle(
                                    color: categoryColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getPriorityColor(goal.priority)
                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  goal.priority.displayName,
                                  style: TextStyle(
                                    color: _getPriorityColor(goal.priority),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Progress Section
                tasksAsync.when(
                  data: (tasks) {
                    final completedCount = tasks
                        .where((t) => t.status == TaskStatus.completed)
                        .length;
                    final totalTasks = tasks.length;
                    final progress = totalTasks > 0
                        ? completedCount / totalTasks
                        : 0.0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Progress',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${(progress * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: categoryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: const Color(0xFF121212),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              categoryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$completedCount of $totalTasks tasks completed',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox(
                    height: 40,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFE91E63),
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  error: (error, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 16),
                // Deadline Section
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? Colors.red.withOpacity(0.1)
                        : const Color(0xFF121212),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isOverdue
                          ? Colors.red.withOpacity(0.3)
                          : Colors.white12,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isOverdue ? Icons.warning_amber_rounded : Icons.calendar_today,
                        size: 16,
                        color: isOverdue ? Colors.red : Colors.white54,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isOverdue
                            ? 'Overdue by ${-daysUntilDeadline} days'
                            : daysUntilDeadline == 0
                                ? 'Due today'
                                : daysUntilDeadline == 1
                                    ? 'Due tomorrow'
                                    : '$daysUntilDeadline days remaining',
                        style: TextStyle(
                          color: isOverdue ? Colors.red : Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('MMM d, yyyy').format(goal.deadline),
                        style: TextStyle(
                          color: isOverdue ? Colors.red : Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(Priority priority) {
    switch (priority) {
      case Priority.low:
        return const Color(0xFF4CAF50);
      case Priority.medium:
        return const Color(0xFFFF9800);
      case Priority.high:
        return const Color(0xFFE91E63);
    }
  }

  Color _getCategoryColor(GoalCategory category) {
    switch (category) {
      case GoalCategory.health:
        return const Color(0xFF4CAF50);
      case GoalCategory.career:
        return const Color(0xFF2196F3);
      case GoalCategory.finance:
        return const Color(0xFFFF9800);
      case GoalCategory.learning:
        return const Color(0xFF9C27B0);
      case GoalCategory.personal:
        return const Color(0xFFE91E63);
    }
  }
}

/// Provider for all tasks in a goal (reused from goal_detail_screen)
final allTasksForGoalProvider = FutureProvider.family<List<Task>, String>(
  (ref, goalId) async {
    final repository = ref.watch(taskRepositoryProvider);
    return await repository.getTasksByGoalId(goalId);
  },
);
