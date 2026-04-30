import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../shared/models/assignment_model.dart';
import '../../data/datasources/assignment_firestore_datasource.dart';
import '../../data/datasources/assignment_local_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../subjects/presentation/providers/subjects_provider.dart';

// ── Real-time assignments stream ──────────────────────────────
final assignmentsStreamProvider =
    StreamProvider<List<AssignmentModel>>((ref) {
  final authState = ref.watch(authProvider);
  final semester = ref.watch(currentSemesterProvider);

  return authState.when(
    data: (auth) {
      if (!auth.isLoggedIn || auth.uid == null) {
        return Stream.fromFuture(
          sl<AssignmentLocalDataSource>().getAssignments(semester),
        );
      }
      return sl<AssignmentFirestoreDataSource>()
          .watchAssignments(auth.uid!, semester);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Derived: pending sorted by due date ───────────────────────
final pendingAssignmentsProvider =
    Provider<AsyncValue<List<AssignmentModel>>>((ref) {
  return ref.watch(assignmentsStreamProvider).whenData(
        (list) => list.where((a) => !a.isCompleted).toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate)),
      );
});

// ── Derived: completed ────────────────────────────────────────
final completedAssignmentsProvider =
    Provider<AsyncValue<List<AssignmentModel>>>((ref) {
  return ref.watch(assignmentsStreamProvider).whenData(
        (list) => list.where((a) => a.isCompleted).toList(),
      );
});

// ── Mutations ─────────────────────────────────────────────────
final assignmentsMutationProvider =
    AsyncNotifierProvider<AssignmentsMutationNotifier, void>(
  AssignmentsMutationNotifier.new,
);

class AssignmentsMutationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  String? get _uid => ref.read(authProvider).valueOrNull?.uid;

  Future<void> addAssignment({
    required String title,
    required String subjectId,
    required String subjectName,
    required int subjectColorValue,
    required DateTime dueDate,
    required String priority,
    required String description,
    required String type,
  }) async {
    final semester = ref.read(currentSemesterProvider);
    final assignment = AssignmentModel(
      id: const Uuid().v4(),
      title: title,
      subjectId: subjectId,
      subjectName: subjectName,
      subjectColorValue: subjectColorValue,
      dueDate: dueDate,
      priority: priority,
      description: description,
      type: type,
      semester: semester,
    );

    final uid = _uid;
    if (uid != null) {
      await sl<AssignmentFirestoreDataSource>().addAssignment(uid, assignment);
    } else {
      await sl<AssignmentLocalDataSource>().addAssignment(assignment);
    }
  }

  Future<void> toggleComplete(AssignmentModel assignment) async {
    final updated = assignment.copyWith(isCompleted: !assignment.isCompleted);
    final uid = _uid;
    if (uid != null) {
      await sl<AssignmentFirestoreDataSource>()
          .updateAssignment(uid, updated);
    } else {
      await sl<AssignmentLocalDataSource>().updateAssignment(updated);
    }
  }

  Future<void> deleteAssignment(AssignmentModel assignment) async {
    final uid = _uid;
    if (uid != null) {
      await sl<AssignmentFirestoreDataSource>()
          .deleteAssignment(uid, assignment.id);
    } else {
      await sl<AssignmentLocalDataSource>()
          .deleteAssignment(assignment.id, assignment.semester);
    }
  }
}
