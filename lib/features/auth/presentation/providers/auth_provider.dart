import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/service_locator.dart';
import '../../data/datasources/firebase_auth_datasource.dart';

// ── Current Firebase user stream ──────────────────────────────
final firebaseUserProvider = StreamProvider<User?>((ref) {
  return sl<FirebaseAuthDataSource>().authStateChanges;
});

// ── Auth state ────────────────────────────────────────────────
class AuthState {
  final bool isLoggedIn;
  final String? uid;
  final String? name;
  final String? email;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isLoggedIn = false,
    this.uid,
    this.name,
    this.email,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    String? uid,
    String? name,
    String? email,
    bool? isLoading,
    String? error,
  }) =>
      AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        uid: uid ?? this.uid,
        name: name ?? this.name,
        email: email ?? this.email,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthState> {
  FirebaseAuthDataSource get _auth => sl<FirebaseAuthDataSource>();

  @override
  Future<AuthState> build() async {
    final user = _auth.currentUser;
    if (user == null) return const AuthState();
    return AuthState(
      isLoggedIn: true,
      uid: user.uid,
      name: user.displayName,
      email: user.email,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final user = await _auth.signUp(
          email: email, password: password, name: name);
      state = AsyncData(AuthState(
        isLoggedIn: true,
        uid: user.uid,
        name: user.displayName ?? name,
        email: user.email,
      ));
    } catch (e) {
      final msg = e.toString().replaceAll(RegExp(r'AppException\([^)]*\):\s*'), '');
      state = AsyncData(AuthState(error: msg));
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final user = await _auth.signIn(email: email, password: password);
      state = AsyncData(AuthState(
        isLoggedIn: true,
        uid: user.uid,
        name: user.displayName,
        email: user.email,
      ));
    } catch (e) {
      // Extract clean message — strip AppException wrapper if present
      final msg = e.toString().replaceAll(RegExp(r'AppException\([^)]*\):\s*'), '');
      state = AsyncData(AuthState(error: msg));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    state = const AsyncData(AuthState(isLoggedIn: false));
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordReset(email);
  }
}
