import '../../../../shared/models/assignment_model.dart';
import '../../domain/repositories/assignment_repository.dart';
import '../datasources/assignment_local_datasource.dart';

class AssignmentRepositoryImpl implements AssignmentRepository {
  final AssignmentLocalDataSource _local;
  const AssignmentRepositoryImpl(this._local);

  @override
  Future<List<AssignmentModel>> getAssignments(String semester) =>
      _local.getAssignments(semester);

  @override
  Future<void> addAssignment(AssignmentModel assignment) =>
      _local.addAssignment(assignment);

  @override
  Future<void> updateAssignment(AssignmentModel assignment) =>
      _local.updateAssignment(assignment);

  @override
  Future<void> deleteAssignment(String id) async {
    // semester handled at provider level
  }

  @override
  Future<void> toggleComplete(String id) async {
    // semester handled at provider level
  }
}
