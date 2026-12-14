import 'api_client.dart';
import 'session_store.dart';

class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient();
  final ApiClient _client;

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final data = await _client.post(
      '/users/login/',
      auth: false,
      body: {'username': username.trim(), 'password': password},
    ) as Map<String, dynamic>;

    final access = data['access'] as String?;
    final refresh = data['refresh'] as String?;
    if (access == null || refresh == null) {
      throw ApiException(0, 'Invalid login response from server');
    }

    final user = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : null;
    SessionStore.instance.setSession(access: access, refresh: refresh, user: user);
    return data;
  }

  Future<void> logout() async {
    final refresh = SessionStore.instance.refreshToken;
    try {
      if (refresh != null && refresh.isNotEmpty) {
        await _client.post('/users/logout/', body: {'refresh': refresh});
      }
    } finally {
      SessionStore.instance.clear();
    }
  }

  Future<Map<String, dynamic>> me() async {
    final data = await _client.get('/users/me/') as Map<String, dynamic>;
    SessionStore.instance.currentUser = data;
    return data;
  }
}
