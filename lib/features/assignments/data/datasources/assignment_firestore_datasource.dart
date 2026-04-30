import '../../../../core/firebase/firebase_service.dart';
import '../../../../shared/models/assignment_model.dart';

class AssignmentFirestoreDataSource {
  final FirebaseService _firebase;
  const AssignmentFirestoreDataSource(this._firebase);

  Stream<List<AssignmentModel>> watchAssignments(String uid, String semester) {
    return _firebase
        .assignmentsRef(uid)
        .where('semester', isEqualTo: semester)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AssignmentModel.fromJson({...d.data(), 'id': d.id}))
            .toList());
  }

  Future<void> addAssignment(String uid, AssignmentModel assignment) async {
    await _firebase
        .assignmentsRef(uid)
        .doc(assignment.id)
        .set(assignment.toJson());
  }

  Future<void> updateAssignment(String uid, AssignmentModel assignment) async {
    await _firebase
        .assignmentsRef(uid)
        .doc(assignment.id)
        .update(assignment.toJson());
  }

  Future<void> deleteAssignment(String uid, String assignmentId) async {
    await _firebase.assignmentsRef(uid).doc(assignmentId).delete();
  }
}
