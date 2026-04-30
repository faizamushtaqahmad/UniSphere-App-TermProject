import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../shared/models/grade_model.dart';
import '../../data/datasources/grade_firestore_datasource.dart';
import '../../data/datasources/grade_local_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../subjects/presentation/providers/subjects_provider.dart';

// ── Real-time grades stream ───────────────────────────────────
final gradesStreamProvider = StreamProvider<List<GradeModel>>((ref) {
  final authState = ref.watch(authProvider);
  final semester = ref.watch(currentSemesterProvider);

  return authState.when(
    data: (auth) {
      if (!auth.isLoggedIn || auth.uid == null) {
        return Stream.fromFuture(
          sl<GradeLocalDataSource>().getGrades(semester),
        );
      }
      return sl<GradeFirestoreDataSource>()
          .watchGrades(auth.uid!, semester);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Real-time CGPA stream ─────────────────────────────────────
final cgpaStreamProvider = StreamProvider<double>((ref) {
  final authState = ref.watch(authProvider);
  return authState.when(
    data: (auth) {
      if (!auth.isLoggedIn || auth.uid == null) return Stream.value(0.0);
      return sl<GradeFirestoreDataSource>().watchCGPA(auth.uid!);
    },
    loading: () => Stream.value(0.0),
    error: (_, __) => Stream.value(0.0),
  );
});

// ── Semester GPA (derived, no logic in UI) ────────────────────
final semesterGpaProvider = Provider<double>((ref) {
  final grades = ref.watch(gradesStreamProvider).valueOrNull ?? [];
  if (grades.isEmpty) return 0.0;
  return grades.fold(0.0, (sum, g) => sum + g.gradePoints) / grades.length;
});

// ── Mutations ─────────────────────────────────────────────────
final gradesMutationProvider =
    AsyncNotifierProvider<GradesMutationNotifier, void>(
  GradesMutationNotifier.new,
);

class GradesMutationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  String? get _uid => ref.read(authProvider).valueOrNull?.uid;

  Future<void> addGrade({
    required String subjectId,
    required String subjectName,
    required int subjectColorValue,
    required double marksObtained,
    required double totalMarks,
    required String examType,
  }) async {
    final semester = ref.read(currentSemesterProvider);
    final grade = GradeModel(
      id: const Uuid().v4(),
      subjectId: subjectId,
      subjectName: subjectName,
      subjectColorValue: subjectColorValue,
      marksObtained: marksObtained,
      totalMarks: totalMarks,
      examType: examType,
      date: DateTime.now(),
      semester: semester,
    );

    final uid = _uid;
    if (uid != null) {
      await sl<GradeFirestoreDataSource>().addGrade(uid, grade);
    } else {
      await sl<GradeLocalDataSource>().addGrade(grade);
    }
  }

  Future<void> deleteGrade(GradeModel grade) async {
    final uid = _uid;
    if (uid != null) {
      await sl<GradeFirestoreDataSource>().deleteGrade(uid, grade.id);
    } else {
      await sl<GradeLocalDataSource>().deleteGrade(grade.id, grade.semester);
    }
  }
}
