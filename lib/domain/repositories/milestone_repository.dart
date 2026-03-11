import '../models/milestone.dart';

/// Repository interface for milestones
abstract class MilestoneRepository {
  Future<String> createMilestone(Milestone milestone);
  Future<Milestone?> getMilestoneById(String id);
  Future<List<Milestone>> getMilestonesByGoalId(String goalId);
  Future<void> updateMilestone(Milestone milestone);
  Future<void> deleteMilestone(String id);
}

