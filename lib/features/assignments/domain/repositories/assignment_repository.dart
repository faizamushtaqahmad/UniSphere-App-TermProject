import '../../../../shared/models/assignment_model.dart';

abstract class AssignmentRepository {
  Future<List<AssignmentModel>> getAssignments(String semester);
  Future<void> addAssignment(AssignmentModel assignment);
  Future<void> updateAssignment(AssignmentModel assignment);
  Future<void> deleteAssignment(String id);
  Future<void> toggleComplete(String id);
}
