import '../../../../core/firebase/firebase_service.dart';
import '../../../../shared/models/grade_model.dart';

class GradeFirestoreDataSource {
  final FirebaseService _firebase;
  const GradeFirestoreDataSource(this._firebase);

  Stream<List<GradeModel>> watchGrades(String uid, String semester) {
    return _firebase
        .gradesRef(uid)
        .where('semester', isEqualTo: semester)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => GradeModel.fromJson({...d.data(), 'id': d.id}))
            .toList());
  }

  Future<void> addGrade(String uid, GradeModel grade) async {
    await _firebase.gradesRef(uid).doc(grade.id).set(grade.toJson());
  }

  Future<void> updateGrade(String uid, GradeModel grade) async {
    await _firebase.gradesRef(uid).doc(grade.id).update(grade.toJson());
  }

  Future<void> deleteGrade(String uid, String gradeId) async {
    await _firebase.gradesRef(uid).doc(gradeId).delete();
  }

  /// Real-time CGPA across all semesters
  Stream<double> watchCGPA(String uid) {
    return _firebase
        .gradesRef(uid)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return 0.0;
      final grades = snap.docs
          .map((d) => GradeModel.fromJson({...d.data(), 'id': d.id}))
          .toList();
      double total = grades.fold(0.0, (sum, g) => sum + g.gradePoints);
      return total / grades.length;
    });
  }
}
