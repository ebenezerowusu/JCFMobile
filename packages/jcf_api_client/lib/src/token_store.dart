import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the opaque access/refresh tokens in the platform secure store
/// (iOS Keychain / Android Keystore), alongside a snapshot of the signed-in
/// member so the app still knows who is signed in when it starts offline.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessKey = 'jcf_access_token';
  static const _refreshKey = 'jcf_refresh_token';
  static const _memberKey = 'jcf_member_snapshot';

  Future<String?> get accessToken => _storage.read(key: _accessKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshKey);

  /// The last profile the server returned for this session, as JSON. It
  /// holds a name, email and phone, which is why it lives here and not in
  /// shared preferences — and why [clear] removes it with the tokens.
  Future<String?> get memberSnapshot => _storage.read(key: _memberKey);

  Future<void> save({required String access, required String refresh}) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<void> saveMemberSnapshot(String json) =>
      _storage.write(key: _memberKey, value: json);

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _memberKey);
  }
}
