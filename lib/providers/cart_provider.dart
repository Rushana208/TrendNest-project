import 'package:flutter/material.dart';
import '../models/product.dart';
import '../utils/error_handler.dart';

class CartItem {
  final Product product;
  int quantity;
  final String? variant;
  final int colorIndex;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.variant,
    this.colorIndex = 0,
  });

  double get total => product.price * quantity;

  Map<String, dynamic> toOrderItem() {
    return {
      'productId': product.id,
      'name': product.name,
      'image': product.image,
      'price': product.price,
      'quantity': quantity,
      'variant': variant,
    };
  }
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  bool get isEmpty => _items.isEmpty;

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.total);

  static const double delivery = 300.0;

  double get total => subtotal + delivery;

  void addItem(Product product, {String? variant, int colorIndex = 0}) {
    final existingIndex = _items.indexWhere(
      (item) =>
          item.product.id == product.id && item.variant == variant,
    );

    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(
        product: product,
        variant: variant,
        colorIndex: colorIndex,
      ));
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void incrementItem(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementItem(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity <= 1) {
        _items.removeAt(index);
      } else {
        _items[index].quantity--;
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  void showAddedToCartSnackBar(BuildContext context, String productName) {
    ErrorHandler.showToast(context, '$productName added to cart!');
  }
}
