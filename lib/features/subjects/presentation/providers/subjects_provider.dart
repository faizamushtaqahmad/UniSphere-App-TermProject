import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../shared/models/subject_model.dart';
import '../../data/datasources/subject_firestore_datasource.dart';
import '../../data/datasources/subject_local_datasource.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// ── Current semester ──────────────────────────────────────────
final currentSemesterProvider = StateProvider<String>((ref) => 'Fall 2024');

// ── Real-time subjects stream from Firestore ──────────────────
final subjectsStreamProvider = StreamProvider<List<SubjectModel>>((ref) {
  final authState = ref.watch(authProvider);
  final semester = ref.watch(currentSemesterProvider);

  return authState.when(
    data: (auth) {
      if (!auth.isLoggedIn || auth.uid == null) {
        // Offline: return local data as stream
        return Stream.fromFuture(
          sl<SubjectLocalDataSource>().getSubjects(semester),
        );
      }
      return sl<SubjectFirestoreDataSource>()
          .watchSubjects(auth.uid!, semester);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Subjects notifier for mutations ──────────────────────────
final subjectsMutationProvider =
    AsyncNotifierProvider<SubjectsMutationNotifier, void>(
  SubjectsMutationNotifier.new,
);

class SubjectsMutationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  String? get _uid =>
      ref.read(authProvider).valueOrNull?.uid;

  Future<void> addSubject({
    required String name,
    required String code,
    required String instructor,
    required int colorValue,
    required int creditHours,
    required List<String> schedule,
    required String room,
  }) async {
    final semester = ref.read(currentSemesterProvider);
    final subject = SubjectModel(
      id: const Uuid().v4(),
      name: name,
      code: code,
      instructor: instructor,
      colorValue: colorValue,
      creditHours: creditHours,
      progress: 0,
      totalClasses: 0,
      attendedClasses: 0,
      schedule: schedule,
      room: room,
      semester: semester,
    );

    final uid = _uid;
    if (uid != null) {
      await sl<SubjectFirestoreDataSource>().addSubject(uid, subject);
    } else {
      await sl<SubjectLocalDataSource>().addSubject(subject);
    }
  }

  Future<void> updateSubject(SubjectModel subject) async {
    final uid = _uid;
    if (uid != null) {
      await sl<SubjectFirestoreDataSource>().updateSubject(uid, subject);
    } else {
      await sl<SubjectLocalDataSource>().updateSubject(subject);
    }
  }

  Future<void> deleteSubject(SubjectModel subject) async {
    final uid = _uid;
    if (uid != null) {
      await sl<SubjectFirestoreDataSource>()
          .deleteSubject(uid, subject.id);
    } else {
      await sl<SubjectLocalDataSource>()
          .deleteSubject(subject.id, subject.semester);
    }
  }

  Future<void> markAttendance(SubjectModel subject, bool attended) async {
    final updated = subject.copyWith(
      totalClasses: subject.totalClasses + 1,
      attendedClasses:
          attended ? subject.attendedClasses + 1 : subject.attendedClasses,
    );
    await updateSubject(updated);
  }
}
