import '../../../../shared/models/subject_model.dart';

abstract class SubjectRepository {
  Future<List<SubjectModel>> getSubjects(String semester);
  Future<SubjectModel?> getSubjectById(String id);
  Future<void> addSubject(SubjectModel subject);
  Future<void> updateSubject(SubjectModel subject);
  Future<void> deleteSubject(String id);
  Future<void> markAttendance(String subjectId, bool attended);
}
