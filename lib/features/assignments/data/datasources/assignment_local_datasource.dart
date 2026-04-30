import 'dart:convert';
import '../../../../core/storage/local_storage.dart';
import '../../../../shared/models/assignment_model.dart';

class AssignmentLocalDataSource {
  final LocalStorage _storage;
  static const _key = 'assignments_data';

  const AssignmentLocalDataSource(this._storage);

  Future<List<AssignmentModel>> getAssignments(String semester) async {
    final raw = _storage.getString('${_key}_$semester');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AssignmentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save(String semester, List<AssignmentModel> items) async {
    final encoded = jsonEncode(items.map((a) => a.toJson()).toList());
    await _storage.setString('${_key}_$semester', encoded);
  }

  Future<void> addAssignment(AssignmentModel assignment) async {
    final list = await getAssignments(assignment.semester);
    list.add(assignment);
    await _save(assignment.semester, list);
  }

  Future<void> updateAssignment(AssignmentModel assignment) async {
    final list = await getAssignments(assignment.semester);
    final idx = list.indexWhere((a) => a.id == assignment.id);
    if (idx != -1) {
      list[idx] = assignment;
      await _save(assignment.semester, list);
    }
  }

  Future<void> deleteAssignment(String id, String semester) async {
    final list = await getAssignments(semester);
    list.removeWhere((a) => a.id == id);
    await _save(semester, list);
  }

  Future<void> toggleComplete(String id, String semester) async {
    final list = await getAssignments(semester);
    final idx = list.indexWhere((a) => a.id == id);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(isCompleted: !list[idx].isCompleted);
      await _save(semester, list);
    }
  }
}
