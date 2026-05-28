import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String name;
  final String image;
  final double price;
  final int quantity;
  final String? variant;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.price,
    this.quantity = 1,
    this.variant,
  });

  factory OrderItem.fromFirestore(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      name: data['name'] ?? '',
      image: data['image'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      quantity: data['quantity'] ?? 1,
      variant: data['variant'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'name': name,
      'image': image,
      'price': price,
      'quantity': quantity,
      'variant': variant,
    };
  }

  double get total => price * quantity;
}

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double delivery;
  final double discount;
  final double total;
  final String status;
  final DateTime createdAt;
  final String? addressId;

  const Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    this.delivery = 15.0,
    this.discount = 0.0,
    required this.total,
    required this.status,
    required this.createdAt,
    this.addressId,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final itemsData = data['items'] as List<dynamic>? ?? [];
    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: itemsData
          .map((e) => OrderItem.fromFirestore(e as Map<String, dynamic>))
          .toList(),
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      delivery: (data['delivery'] ?? 15.0).toDouble(),
      discount: (data['discount'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      addressId: data['addressId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'items': items.map((e) => e.toFirestore()).toList(),
      'subtotal': subtotal,
      'delivery': delivery,
      'discount': discount,
      'total': total,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'addressId': addressId,
    };
  }

  Order copyWith({String? status}) {
    return Order(
      id: id,
      userId: userId,
      items: items,
      subtotal: subtotal,
      delivery: delivery,
      discount: discount,
      total: total,
      status: status ?? this.status,
      createdAt: createdAt,
      addressId: addressId,
    );
  }
}
