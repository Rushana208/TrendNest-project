import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../utils/error_handler.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _service;

  List<Order> _orders = [];
  bool _isLoading = false;
  AppError? _error;
  StreamSubscription<List<Order>>? _ordersSubscription;

  OrderProvider({required OrderService service})
      : _service = service;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  AppError? get error => _error;

  void listenToOrders(String userId) {
    _ordersSubscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _ordersSubscription = _service.streamUserOrders(userId).listen(
      (orders) {
        _orders = orders;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e is AppError ? e : ErrorHandler.categorize(e);
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> loadOrders(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _service.getUserOrders(userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> placeOrder(Order order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final orderId = await _service.placeOrder(order);
      _isLoading = false;
      notifyListeners();
      return orderId;
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }
}
