import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../utils/error_handler.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserService _userService;

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _user;
  AppError? _error;

  AuthProvider({
    required AuthService authService,
    required UserService userService,
  })  : _authService = authService,
        _userService = userService {
    _init();
  }

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  AppError? get error => _error;

  void _init() {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        try {
          _user = await _userService.getUser(firebaseUser.uid);
          _status = AuthStatus.authenticated;
        } catch (_) {
          _user = null;
          _status = AuthStatus.unauthenticated;
        }
      } else {
        _user = null;
        _status = AuthStatus.unauthenticated;
      }
      notifyListeners();
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.signIn(email: email, password: password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      final err = e as AppError;
      _error = err;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      ErrorHandler.showSnackBar(context, err);
      return false;
    }
  }

  Future<bool> signUp({
    required String username,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.signUp(
        username: username,
        email: email,
        password: password,
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      final err = e as AppError;
      _error = err;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      ErrorHandler.showSnackBar(context, err);
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (_user == null) return;
    try {
      _user = await _userService.getUser(_user!.id);
      notifyListeners();
    } catch (_) {}
  }
}
