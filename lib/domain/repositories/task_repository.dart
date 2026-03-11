import '../models/task.dart';
import '../models/task_status.dart';

/// Repository interface for tasks
abstract class TaskRepository {
  Future<String> createTask(Task task);
  Future<Task?> getTaskById(String id);
  Future<List<Task>> getTasksByMilestoneId(String milestoneId);
  Future<List<Task>> getTasksByGoalId(String goalId);
  Future<List<Task>> getTasksByStatus(TaskStatus status);
  Future<List<Task>> getTasksByScheduledDate(DateTime date);
  Future<List<Task>> getPendingTasks();
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> markTaskCompleted(String taskId, DateTime completedAt);
  Future<void> markTaskMissed(String taskId);
}

