import '../../domain/models/milestone.dart';
import '../../domain/repositories/milestone_repository.dart';
import '../datasources/milestone_local_datasource.dart';

/// Implementation of MilestoneRepository using SQLite
class MilestoneRepositoryImpl implements MilestoneRepository {
  final MilestoneLocalDataSource _dataSource;

  MilestoneRepositoryImpl(this._dataSource);

  @override
  Future<String> createMilestone(Milestone milestone) async {
    return await _dataSource.createMilestone(milestone);
  }

  @override
  Future<Milestone?> getMilestoneById(String id) async {
    return await _dataSource.getMilestoneById(id);
  }

  @override
  Future<List<Milestone>> getMilestonesByGoalId(String goalId) async {
    return await _dataSource.getMilestonesByGoalId(goalId);
  }

  @override
  Future<void> updateMilestone(Milestone milestone) async {
    return await _dataSource.updateMilestone(milestone);
  }

  @override
  Future<void> deleteMilestone(String id) async {
    return await _dataSource.deleteMilestone(id);
  }
}

