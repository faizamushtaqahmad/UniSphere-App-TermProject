abstract class AuthRepository {
  Future<bool> isLoggedIn();
  Future<void> saveSession({required String userId, required String name, required String email});
  Future<Map<String, String?>> getSession();
  Future<void> clearSession();
}
