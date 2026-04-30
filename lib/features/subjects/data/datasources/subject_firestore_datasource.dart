import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/firebase/firebase_service.dart';
import '../../../../shared/models/subject_model.dart';

class SubjectFirestoreDataSource {
  final FirebaseService _firebase;
  const SubjectFirestoreDataSource(this._firebase);

  Stream<List<SubjectModel>> watchSubjects(String uid, String semester) {
    return _firebase
        .subjectsRef(uid)
        .where('semester', isEqualTo: semester)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => SubjectModel.fromJson({...d.data(), 'id': d.id}))
            .toList());
  }

  Future<void> addSubject(String uid, SubjectModel subject) async {
    await _firebase
        .subjectsRef(uid)
        .doc(subject.id)
        .set(subject.toJson());
  }

  Future<void> updateSubject(String uid, SubjectModel subject) async {
    await _firebase
        .subjectsRef(uid)
        .doc(subject.id)
        .update(subject.toJson());
  }

  Future<void> deleteSubject(String uid, String subjectId) async {
    await _firebase.subjectsRef(uid).doc(subjectId).delete();
  }
}
