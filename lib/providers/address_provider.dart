import 'package:flutter/material.dart';
import '../models/address.dart';
import '../services/address_service.dart';
import '../utils/error_handler.dart';

class AddressProvider extends ChangeNotifier {
  final AddressService _service;

  List<Address> _addresses = [];
  bool _isLoading = false;
  AppError? _error;

  AddressProvider({required AddressService service})
      : _service = service;

  List<Address> get addresses => _addresses;
  bool get isLoading => _isLoading;
  AppError? get error => _error;
  Address? get defaultAddress {
    try {
      return _addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  Future<void> loadAddresses(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _addresses = await _service.getUserAddresses(userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addAddress(Address address) async {
    try {
      final id = await _service.addAddress(address);
      await loadAddresses(address.userId);
      return id;
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      notifyListeners();
      return null;
    }
  }

  Future<void> updateAddress(Address address) async {
    try {
      await _service.updateAddress(address);
      await loadAddresses(address.userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      notifyListeners();
    }
  }

  Future<void> deleteAddress(String addressId, String userId) async {
    try {
      await _service.deleteAddress(addressId, userId);
      await loadAddresses(userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
