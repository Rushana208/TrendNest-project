import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../utils/error_handler.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service;

  List<Product> _products = [];
  List<Product> _allProducts = [];
  List<Product> _featuredProducts = [];
  bool _isLoading = false;
  AppError? _error;
  String? _activeCategory;
  String? _activeSubCategory;

  ProductProvider({required ProductService service})
      : _service = service;

  List<Product> get products => _products;
  List<Product> get featuredProducts => _featuredProducts;
  bool get isLoading => _isLoading;
  AppError? get error => _error;
  String? get activeCategory => _activeCategory;
  String? get activeSubCategory => _activeSubCategory;

  Future<void> loadProducts({String? category}) async {
    _isLoading = true;
    _activeCategory = category;
    _activeSubCategory = null;
    _error = null;
    notifyListeners();

    try {
      _allProducts = await _service.getProducts(category: category);
      _products = List.from(_allProducts);
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterBySubCategory(String? subCategory) {
    _activeSubCategory = subCategory;
    if (subCategory == null) {
      _products = List.from(_allProducts);
    } else {
      _products = _allProducts
          .where((p) => p.subCategory == subCategory)
          .toList();
    }
    notifyListeners();
  }

  Future<void> loadFeaturedProducts() async {
    try {
      _featuredProducts = await _service.getFeaturedProducts();
      notifyListeners();
    } catch (e) {
      _error = e is AppError ? e : ErrorHandler.categorize(e);
      notifyListeners();
    }
  }

  Future<Product> getProductById(String productId) async {
    try {
      return await _service.getProduct(productId);
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  void setCategory(String? category) {
    if (_activeCategory != category) {
      loadProducts(category: category);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
