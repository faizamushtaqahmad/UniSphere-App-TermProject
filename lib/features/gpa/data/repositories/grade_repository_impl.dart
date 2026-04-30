import '../../../../shared/models/grade_model.dart';
import '../../domain/repositories/grade_repository.dart';
import '../datasources/grade_local_datasource.dart';

class GradeRepositoryImpl implements GradeRepository {
  final GradeLocalDataSource _local;
  const GradeRepositoryImpl(this._local);

  @override
  Future<List<GradeModel>> getGrades(String semester) =>
      _local.getGrades(semester);

  @override
  Future<void> addGrade(GradeModel grade) => _local.addGrade(grade);

  @override
  Future<void> updateGrade(GradeModel grade) => _local.updateGrade(grade);

  @override
  Future<void> deleteGrade(String id) async {
    // semester handled at provider level
  }

  @override
  Future<double> calculateCGPA() async {
    final all = await _local.getAllGrades();
    if (all.isEmpty) return 0.0;
    double total = 0;
    for (final g in all) {
      total += g.gradePoints;
    }
    return total / all.length;
  }
}
