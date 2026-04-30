import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase/firebase_service.dart';
import '../storage/local_storage.dart';

import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/subjects/data/datasources/subject_local_datasource.dart';
import '../../features/subjects/data/datasources/subject_firestore_datasource.dart';
import '../../features/assignments/data/datasources/assignment_local_datasource.dart';
import '../../features/assignments/data/datasources/assignment_firestore_datasource.dart';
import '../../features/gpa/data/datasources/grade_local_datasource.dart';
import '../../features/gpa/data/datasources/grade_firestore_datasource.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<LocalStorage>(LocalStorage(prefs));
  sl.registerSingleton<SecureStorage>(SecureStorage(prefs));

  sl.registerSingleton<FirebaseService>(
    FirebaseService(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    ),
  );
  sl.registerSingleton<FirebaseAuthDataSource>(
    FirebaseAuthDataSource(FirebaseAuth.instance),
  );

  sl.registerSingleton<SubjectLocalDataSource>(
    SubjectLocalDataSource(sl<LocalStorage>()),
  );
  sl.registerSingleton<SubjectFirestoreDataSource>(
    SubjectFirestoreDataSource(sl<FirebaseService>()),
  );
  sl.registerSingleton<AssignmentLocalDataSource>(
    AssignmentLocalDataSource(sl<LocalStorage>()),
  );
  sl.registerSingleton<AssignmentFirestoreDataSource>(
    AssignmentFirestoreDataSource(sl<FirebaseService>()),
  );
  sl.registerSingleton<GradeLocalDataSource>(
    GradeLocalDataSource(sl<LocalStorage>()),
  );
  sl.registerSingleton<GradeFirestoreDataSource>(
    GradeFirestoreDataSource(sl<FirebaseService>()),
  );
}
