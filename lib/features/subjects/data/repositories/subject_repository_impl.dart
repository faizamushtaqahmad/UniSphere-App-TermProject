import '../../../../shared/models/subject_model.dart';
import '../../domain/repositories/subject_repository.dart';
import '../datasources/subject_local_datasource.dart';

class SubjectRepositoryImpl implements SubjectRepository {
  final SubjectLocalDataSource _local;
  const SubjectRepositoryImpl(this._local);

  @override
  Future<List<SubjectModel>> getSubjects(String semester) =>
      _local.getSubjects(semester);

  @override
  Future<SubjectModel?> getSubjectById(String id) async {
    // Search across all semesters — extend when backend is added
    return null;
  }

  @override
  Future<void> addSubject(SubjectModel subject) => _local.addSubject(subject);

  @override
  Future<void> updateSubject(SubjectModel subject) =>
      _local.updateSubject(subject);

  @override
  Future<void> deleteSubject(String id) async {
    // semester needed — handled at provider level
  }

  @override
  Future<void> markAttendance(String subjectId, bool attended) async {
    // Will be implemented with backend
  }
}
