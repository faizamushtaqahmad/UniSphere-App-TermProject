import '../../../../shared/models/grade_model.dart';

abstract class GradeRepository {
  Future<List<GradeModel>> getGrades(String semester);
  Future<void> addGrade(GradeModel grade);
  Future<void> updateGrade(GradeModel grade);
  Future<void> deleteGrade(String id);
  Future<double> calculateCGPA();
}
