import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/milestone.dart';
import '../../domain/models/task.dart';
import '../../domain/models/task_status.dart';
import '../../domain/models/goal_category.dart';
import '../../domain/models/priority.dart';
import '../../domain/models/energy_level.dart' as energy;
import '../providers/goal_providers.dart';
import '../providers/providers.dart';

/// Screen showing goal details with milestones and tasks
class GoalDetailScreen extends ConsumerWidget {
  final String goalId;

  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalAsync = ref.watch(goalProvider(goalId));
    final milestonesAsync = ref.watch(milestonesProvider(goalId));
    final allTasksAsync = ref.watch(allTasksForGoalProvider(goalId));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Goal Details',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              final goal = goalAsync.value;
              if (goal != null) {
                _showDeleteGoalDialog(context, ref, goal);
              }
            },
          ),
        ],
      ),
      body: goalAsync.when(
        data: (goal) {
          if (goal == null) {
            return const Center(
              child: Text(
                'Goal not found',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }
          return Column(
            children: [
              // Goal Header with Progress
              _buildGoalHeader(context, ref, goal, allTasksAsync),
              // Milestones and Tasks
              Expanded(
                child: milestonesAsync.when(
                  data: (milestones) {
                    if (milestones.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.flag_outlined,
                              size: 64,
                              color: Colors.white38,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No milestones yet',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: milestones.length,
                      itemBuilder: (context, index) {
                        final milestone = milestones[index];
                        return _buildMilestoneCard(
                          context,
                          ref,
                          milestone,
                          index == milestones.length - 1,
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE91E63),
                    ),
                  ),
                  error: (error, stack) => Center(
                    child: Text(
                      'Error: $error',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),
            ],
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

  Widget _buildGoalHeader(
    BuildContext context,
    WidgetRef ref,
    goal,
    AsyncValue<List<Task>> allTasksAsync,
  ) {
    final categoryColor = _getCategoryColor(goal.category);
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF121212),
        border: Border(
          bottom: BorderSide(color: Colors.white12, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Goal Title
          Text(
            goal.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          // Goal Description
          if (goal.description.isNotEmpty)
            Text(
              goal.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          const SizedBox(height: 20),
          // Category and Priority Badges
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: categoryColor,
                    width: 1,
                  ),
                ),
                child: Text(
                  goal.category.displayName,
                  style: TextStyle(
                    color: categoryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _getPriorityColor(goal.priority).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getPriorityColor(goal.priority),
                    width: 1,
                  ),
                ),
                child: Text(
                  goal.priority.displayName,
                  style: TextStyle(
                    color: _getPriorityColor(goal.priority),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Progress Section
          allTasksAsync.when(
            data: (allTasks) {
              final completedCount = allTasks
                  .where((t) => t.status == TaskStatus.completed)
                  .length;
              final totalTasks = allTasks.length;
              final progress = totalTasks > 0 ? completedCount / totalTasks : 0.0;
              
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
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFF1E1E1E),
                      valueColor: AlwaysStoppedAnimation<Color>(categoryColor),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completedCount of $totalTasks tasks completed',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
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
        ],
      ),
    );
  }

  Widget _buildMilestoneCard(
    BuildContext context,
    WidgetRef ref,
    Milestone milestone,
    bool isLast,
  ) {
    final tasksAsync = ref.watch(tasksProvider(milestone.id));
    final isExpanded = ref.watch(milestoneExpandedProvider(milestone.id));

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white12,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          // Milestone Header
          InkWell(
            onTap: () {
              ref.read(milestoneExpandedProvider(milestone.id).notifier).state =
                  !isExpanded;
            },
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          milestone.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.white54,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d, yyyy').format(milestone.targetDate),
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  tasksAsync.when(
                    data: (tasks) {
                      final completedCount = tasks
                          .where((t) => t.status == TaskStatus.completed)
                          .length;
                      final totalTasks = tasks.length;
                      final progress = totalTasks > 0
                          ? completedCount / totalTasks
                          : 0.0;
                      
                      return Row(
                        children: [
                          // Progress indicator
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFE91E63).withOpacity(0.2),
                            ),
                            child: Center(
                              child: Text(
                                '${(progress * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  color: Color(0xFFE91E63),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.white54,
                          ),
                        ],
                      );
                    },
                    loading: () => const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Color(0xFFE91E63),
                        strokeWidth: 2,
                      ),
                    ),
                    error: (error, stack) => const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Tasks List (Expandable)
          if (isExpanded)
            tasksAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No tasks yet',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }
                return Column(
                  children: tasks.map((task) {
                    return _buildTaskItem(context, ref, task);
                  }).toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(
                  color: Color(0xFFE91E63),
                ),
              ),
              error: (error, stack) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error: $error',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) {
    final isCompleted = task.status == TaskStatus.completed;
    final energyColor = _getEnergyColor(task.energyRequired);
    final hours = task.estimatedDuration ~/ 60;
    final minutes = task.estimatedDuration % 60;
    final durationText = hours > 0
        ? '${hours} hr, ${minutes} min'
        : '$minutes min';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted
              ? energyColor.withOpacity(0.3)
              : Colors.white12,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Checkbox
          GestureDetector(
            onTap: () async {
              if (!isCompleted) {
                await ref.read(taskRepositoryProvider).markTaskCompleted(
                      task.id,
                      DateTime.now(),
                    );
                ref.invalidate(tasksProvider(task.milestoneId));
                ref.refresh(allTasksForGoalProvider(task.goalId));
              }
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted
                      ? energyColor
                      : Colors.white38,
                  width: 2,
                ),
                color: isCompleted
                    ? energyColor
                    : Colors.transparent,
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          // Task Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    decoration: isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: energyColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getEnergyIcon(task.energyRequired),
                            size: 12,
                            color: energyColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            task.energyRequired.displayName,
                            style: TextStyle(
                              color: energyColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      durationText,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Edit and Delete Menu
          if (!isCompleted)
            PopupMenuButton<String>(
              icon: const Icon(
                Icons.more_vert,
                color: Colors.white54,
                size: 20,
              ),
              color: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.white12),
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditTaskDialog(context, ref, task);
                } else if (value == 'delete') {
                  _showDeleteTaskDialog(context, ref, task);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.edit,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Edit',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, WidgetRef ref, Task task) async {
    // Check if task is completed
    if (task.status == TaskStatus.completed) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot edit completed tasks'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Check if goal is completed (all tasks completed)
    final allTasks = await ref.read(taskRepositoryProvider).getTasksByGoalId(task.goalId);
    final allTasksCompleted = allTasks.isNotEmpty && 
        allTasks.every((t) => t.status == TaskStatus.completed);

    if (allTasksCompleted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot edit tasks from a completed goal'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description ?? '');
    final durationController = TextEditingController(
      text: '${task.estimatedDuration ~/ 60}:${(task.estimatedDuration % 60).toString().padLeft(2, '0')}',
    );
    var selectedEnergy = task.energyRequired;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Task',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF121212),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE91E63)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description (optional)',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF121212),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE91E63)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: durationController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Duration (HH:MM)',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: const Color(0xFF121212),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE91E63)),
                    ),
                    hintText: '1:30',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Energy Required',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: energy.EnergyRequirement.values.map((energy) {
                    final isSelected = selectedEnergy == energy;
                    final color = _getEnergyColor(energy);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedEnergy = energy),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.2)
                                : const Color(0xFF121212),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? color : Colors.white24,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                _getEnergyIcon(energy),
                                color: isSelected ? color : Colors.white54,
                                size: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                energy.displayName.split(' ')[1],
                                style: TextStyle(
                                  color: isSelected ? color : Colors.white54,
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Colors.white24),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (titleController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a task title'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // Parse duration
                          int durationMinutes = 0;
                          try {
                            final parts = durationController.text.split(':');
                            if (parts.length == 2) {
                              final hours = int.parse(parts[0]);
                              final minutes = int.parse(parts[1]);
                              durationMinutes = hours * 60 + minutes;
                            } else {
                              durationMinutes = int.parse(durationController.text);
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Invalid duration format. Use HH:MM or minutes'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          final updatedTask = task.copyWith(
                            title: titleController.text.trim(),
                            description: descriptionController.text.trim().isEmpty
                                ? null
                                : descriptionController.text.trim(),
                            estimatedDuration: durationMinutes,
                            energyRequired: selectedEnergy,
                          );

                          await ref.read(taskRepositoryProvider).updateTask(updatedTask);
                          ref.invalidate(tasksProvider(task.milestoneId));
                          ref.refresh(allTasksForGoalProvider(task.goalId));

                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Task updated successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE91E63),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteTaskDialog(BuildContext context, WidgetRef ref, Task task) async {
    // Check if goal is completed (all tasks completed)
    final allTasks = await ref.read(taskRepositoryProvider).getTasksByGoalId(task.goalId);
    final allTasksCompleted = allTasks.isNotEmpty && 
        allTasks.every((t) => t.status == TaskStatus.completed);

    if (allTasksCompleted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot delete tasks from a completed goal'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (task.status == TaskStatus.completed) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot delete completed tasks'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Delete Task',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${task.title}"? This action cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(taskRepositoryProvider).deleteTask(task.id);
              ref.invalidate(tasksProvider(task.milestoneId));
              ref.refresh(allTasksForGoalProvider(task.goalId));

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteGoalDialog(BuildContext context, WidgetRef ref, goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Delete Goal',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${goal.title}"? This action cannot be undone and will delete all associated milestones and tasks.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(goalRepositoryProvider).deleteGoal(goal.id);
              ref.invalidate(goalsProvider);

              if (context.mounted) {
                // Pop the dialog
                Navigator.pop(context);
                // Pop the screen
                Navigator.pop(context);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Goal deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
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

  Color _getEnergyColor(energy.EnergyRequirement energyReq) {
    switch (energyReq) {
      case energy.EnergyRequirement.low:
        return const Color(0xFF4CAF50);
      case energy.EnergyRequirement.medium:
        return const Color(0xFF2196F3);
      case energy.EnergyRequirement.high:
        return const Color(0xFFE91E63);
    }
  }

  IconData _getEnergyIcon(energy.EnergyRequirement energyReq) {
    switch (energyReq) {
      case energy.EnergyRequirement.low:
        return Icons.wb_sunny;
      case energy.EnergyRequirement.medium:
        return Icons.fitness_center;
      case energy.EnergyRequirement.high:
        return Icons.work;
    }
  }
}

/// Provider for milestones by goal
final milestonesProvider = FutureProvider.family<List<Milestone>, String>(
  (ref, goalId) async {
    final repository = ref.watch(milestoneRepositoryProvider);
    return await repository.getMilestonesByGoalId(goalId);
  },
);

/// Provider for tasks by milestone
final tasksProvider = FutureProvider.family<List<Task>, String>(
  (ref, milestoneId) async {
    final repository = ref.watch(taskRepositoryProvider);
    return await repository.getTasksByMilestoneId(milestoneId);
  },
);

/// Provider for all tasks in a goal
final allTasksForGoalProvider = FutureProvider.family<List<Task>, String>(
  (ref, goalId) async {
    final repository = ref.watch(taskRepositoryProvider);
    return await repository.getTasksByGoalId(goalId);
  },
);

/// Provider for milestone expanded state
final milestoneExpandedProvider =
    StateProvider.family<bool, String>((ref, milestoneId) => false);
