import 'package:book/data/model/result.dart';

import 'package:book/data/model/user_data.dart';

import '../../local/app_pref.dart';
import '../user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl._(this._storage);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  static UserRepositoryImpl? _instance;
  final AppPref _storage;

  static UserRepository getInstance() {
    return _instance ??= UserRepositoryImpl._(AppPref.getInstance());
  }

  @override
  bool isLoggedIn() {
    return _storage.currentUserId.isNotEmpty;
  }

  @override
  Future<Result<UserData>> signInWithEmail({
    required String email,
    required String password}) => runCatching<UserData>(() async
  {
    if (email.isEmpty || password.isEmpty) {
      return Error('Email and Password are required');}
    if (!_isValidEmail(email)) {
      return Error('Invalid email');}

    final result = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user;
    if (user != null) {
      _storage.setUserId(user.uid);
      return Success(UserData(
        id: user.uid,
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        photoURL: user.photoURL ?? '',
      ));
    } else {
      throw Exception('User not found');
    }
  });

  @override
  Future<Result<UserData>> registerWithEmail({
    required String email,
    required String password,
    required String confirmPassword}) => runCatching<UserData>(() async
  {
    if (email.isEmpty || password.isEmpty) {
      return Error('Email and Password are required');}
    if (password != confirmPassword) {
      return Error('Passwords do not match');}

    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user;
    if (user != null) {
      _storage.setUserId(user.uid);
      return Success(UserData(
        id: user.uid,
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        photoURL: user.photoURL ?? '',
      ));
    } else {
      throw Exception('User not found');
    }
  });

  @override
  Future<Result<UserData>> signInWithGoogle() => runCatching<UserData>(() async {
    final GoogleSignInAccount googleUser =
        await GoogleSignIn.instance.authenticate();

    final GoogleSignInAuthentication googleAuth =
        googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final result = await _auth.signInWithCredential(credential);

    final user = result.user;

    if (user != null) {
      _storage.setUserId(user.uid);
      return Success(UserData(
        id: user.uid,
        displayName: user.displayName ?? '',
        email: user.email ?? '',
        photoURL: user.photoURL ?? '',
      ));
    } else {
      throw Exception('User not found');
    }
  });

  @override
  Future<Result<void>> signOut() => runCatching<void>(() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
    _storage.setUserId('');
    return Success(null);
  });

  Future<void> forgotPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  @override
  Future<Result<UserData>> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      return Error('User not found');
    }
    return Success(UserData(
      id: user.uid,
      displayName: user.displayName ?? '',
      email: user.email ?? '',
      photoURL: user.photoURL ?? '',
    ));
  }
}
