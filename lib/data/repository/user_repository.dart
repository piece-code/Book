import '../model/result.dart';
import '../model/user_data.dart';

abstract class UserRepository {
  Future<Result<UserData>> registerWithEmail({
    required String email,
    required String password,
    required String confirmPassword,
  });

  Future<Result<UserData>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Result<UserData>> signInWithGoogle();

  Future<Result<void>> signOut();

  // Future<Result<void>> logout();
  //
  // Future<Result<void>> unregister();

  Future<Result<UserData>>  getCurrentUser();

  bool isLoggedIn();
}