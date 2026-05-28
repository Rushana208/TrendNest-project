import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/wishlist_service.dart';
import '../utils/error_handler.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _service;

  List<Product> _wishlistProducts = [];
  List<String> _wishlistProductIds = [];
  bool _isLoading = false;
  bool _initialized = false;
  AppError? _error;

  WishlistProvider({required WishlistService service})
      : _service = service;

  List<Product> get wishlistProducts => _wishlistProducts;
  List<String> get wishlistProductIds => _wishlistProductIds;
  int get itemCount => _wishlistProducts.length;
  bool get isLoading => _isLoading;
  bool get isEmpty => _wishlistProducts.isEmpty;
  AppError? get error => _error;

  void initIfNeeded(String userId) {
    if (!_initialized && userId.isNotEmpty) {
      _initialized = true;
      _service.streamWishlistProductIds(userId).listen((ids) {
        _wishlistProductIds = ids;
        notifyListeners();
      });
    }
  }

  bool isWishlisted(String productId) {
    return _wishlistProductIds.contains(productId);
  }

  Future<void> loadWishlist(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      initIfNeeded(userId);
      _wishlistProducts = await _service.getWishlistProducts(userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleWishlist({
    required String userId,
    required String productId,
  }) async {
    try {
      initIfNeeded(userId);
      await _service.toggleWishlist(
        userId: userId,
        productId: productId,
      );
      await loadWishlist(userId);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      notifyListeners();
    }
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    try {
      await _service.removeFromWishlist(userId, productId);
      await loadWishlist(userId);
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
