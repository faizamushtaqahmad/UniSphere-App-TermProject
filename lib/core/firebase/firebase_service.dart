import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Central access point for Firebase services
class FirebaseService {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  const FirebaseService({
    required this.auth,
    required this.firestore,
  });

  static const String usersCol = 'users';
  static const String subjectsCol = 'subjects';
  static const String assignmentsCol = 'assignments';
  static const String gradesCol = 'grades';

  CollectionReference<Map<String, dynamic>> subjectsRef(String uid) =>
      firestore.collection('$usersCol/$uid/$subjectsCol');

  CollectionReference<Map<String, dynamic>> assignmentsRef(String uid) =>
      firestore.collection('$usersCol/$uid/$assignmentsCol');

  CollectionReference<Map<String, dynamic>> gradesRef(String uid) =>
      firestore.collection('$usersCol/$uid/$gradesCol');
}
