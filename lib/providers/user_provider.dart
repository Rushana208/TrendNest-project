import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import '../utils/error_handler.dart';

class UserProvider extends ChangeNotifier {
  final UserService _service;

  UserModel? _user;
  bool _isLoading = false;
  AppError? _error;

  UserProvider({required UserService service})
      : _service = service;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  AppError? get error => _error;

  Future<void> loadUser(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _service.getUser(userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateUser(UserModel updatedUser,
      {BuildContext? context}) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _service.updateUser(updatedUser);
      _user = updatedUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      _isLoading = false;
      notifyListeners();
      if (context != null) {
        ErrorHandler.showSnackBar(context, _error!);
      }
      return false;
    }
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
