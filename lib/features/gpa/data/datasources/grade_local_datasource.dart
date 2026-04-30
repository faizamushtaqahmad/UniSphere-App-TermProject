import 'dart:convert';
import '../../../../core/storage/local_storage.dart';
import '../../../../shared/models/grade_model.dart';

class GradeLocalDataSource {
  final LocalStorage _storage;
  static const _key = 'grades_data';

  const GradeLocalDataSource(this._storage);

  Future<List<GradeModel>> getGrades(String semester) async {
    final raw = _storage.getString('${_key}_$semester');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => GradeModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<GradeModel>> getAllGrades() async {
    final raw = _storage.getString('${_key}_all');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => GradeModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _save(String semester, List<GradeModel> grades) async {
    final encoded = jsonEncode(grades.map((g) => g.toJson()).toList());
    await _storage.setString('${_key}_$semester', encoded);
  }

  Future<void> addGrade(GradeModel grade) async {
    final list = await getGrades(grade.semester);
    list.add(grade);
    await _save(grade.semester, list);
  }

  Future<void> updateGrade(GradeModel grade) async {
    final list = await getGrades(grade.semester);
    final idx = list.indexWhere((g) => g.id == grade.id);
    if (idx != -1) {
      list[idx] = grade;
      await _save(grade.semester, list);
    }
  }

  Future<void> deleteGrade(String id, String semester) async {
    final list = await getGrades(semester);
    list.removeWhere((g) => g.id == id);
    await _save(semester, list);
  }
}
