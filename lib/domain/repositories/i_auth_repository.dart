abstract interface class IAuthRepository {
  Future<bool> register({
    required String email,
    required String password,
    required String name,
  });

  Future<bool> login({
    required String email,
    required String password,
  });

  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<String?> currentUserName();
  Future<String?> currentUserEmail();
}
