class SessionStore {
  SessionStore._();
  static final SessionStore instance = SessionStore._();

  String? accessToken;
  String? refreshToken;
  Map<String, dynamic>? currentUser;

  bool get isLoggedIn => accessToken != null && accessToken!.isNotEmpty;

  String get role => (currentUser?['role'] as String?)?.trim().toLowerCase() ?? '';

  bool get isAdminLike => role == 'admin' || role == 'manager';

  void setSession({
    required String access,
    required String refresh,
    Map<String, dynamic>? user,
  }) {
    accessToken = access;
    refreshToken = refresh;
    currentUser = user;
  }

  void clear() {
    accessToken = null;
    refreshToken = null;
    currentUser = null;
  }
}
