import '../../../../core/storage/local_storage.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SecureStorage _secure;
  final LocalStorage _local;

  const AuthRepositoryImpl(this._secure, this._local);

  @override
  Future<bool> isLoggedIn() async {
    final token = await _secure.read(StorageKeys.authToken);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> saveSession({
    required String userId,
    required String name,
    required String email,
  }) async {
    await _secure.write(StorageKeys.authToken, 'local_session_$userId');
    await _local.setString(StorageKeys.userId, userId);
    await _local.setString(StorageKeys.userName, name);
    await _local.setString(StorageKeys.userEmail, email);
  }

  @override
  Future<Map<String, String?>> getSession() async {
    return {
      'userId': _local.getString(StorageKeys.userId),
      'name': _local.getString(StorageKeys.userName),
      'email': _local.getString(StorageKeys.userEmail),
    };
  }

  @override
  Future<void> clearSession() async {
    await _secure.deleteAll();
    await _local.clear();
  }
}
