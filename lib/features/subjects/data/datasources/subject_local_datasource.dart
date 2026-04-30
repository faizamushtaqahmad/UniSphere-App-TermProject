import 'dart:convert';
import '../../../../core/storage/local_storage.dart';
import '../../../../shared/models/subject_model.dart';

class SubjectLocalDataSource {
  final LocalStorage _storage;
  static const _key = 'subjects_data';

  const SubjectLocalDataSource(this._storage);

  Future<List<SubjectModel>> getSubjects(String semester) async {
    final raw = _storage.getString('${_key}_$semester');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => SubjectModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveSubjects(String semester, List<SubjectModel> subjects) async {
    final encoded = jsonEncode(subjects.map((s) => s.toJson()).toList());
    await _storage.setString('${_key}_$semester', encoded);
  }

  Future<void> addSubject(SubjectModel subject) async {
    final list = await getSubjects(subject.semester);
    list.add(subject);
    await saveSubjects(subject.semester, list);
  }

  Future<void> updateSubject(SubjectModel subject) async {
    final list = await getSubjects(subject.semester);
    final idx = list.indexWhere((s) => s.id == subject.id);
    if (idx != -1) {
      list[idx] = subject;
      await saveSubjects(subject.semester, list);
    }
  }

  Future<void> deleteSubject(String id, String semester) async {
    final list = await getSubjects(semester);
    list.removeWhere((s) => s.id == id);
    await saveSubjects(semester, list);
  }
}
