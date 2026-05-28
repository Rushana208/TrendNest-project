import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final double price;
  final double? oldPrice;
  final String image;
  final bool isNew;
  final String? badge;
  final bool isSale;
  final int color;
  final String description;
  final double rating;
  final int reviewCount;
  final String category;
  final String? subCategory;
  final List<String> sizes;
  final List<int> colors;
  final bool isWishlisted;
  final bool isSoldOut;
  final bool isFeatured;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    this.oldPrice,
    required this.image,
    this.isNew = false,
    this.badge,
    this.isSale = false,
    this.color = 0xFFF5F5F5,
    this.description = '',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.category = '',
    this.subCategory,
    this.sizes = const [],
    this.colors = const [],
    this.isWishlisted = false,
    this.isSoldOut = false,
    this.isFeatured = false,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      brand: data['brand'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      oldPrice: (data['oldPrice'] as num?)?.toDouble(),
      image: data['image'] ?? '',
      isNew: data['isNew'] ?? false,
      badge: data['badge'],
      isSale: data['isSale'] ?? false,
      color: data['color'] ?? 0xFFF5F5F5,
      description: data['description'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      category: data['category'] ?? '',
      subCategory: data['subCategory'],
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<int>.from(data['colors'] ?? []),
      isWishlisted: data['isWishlisted'] ?? false,
      isSoldOut: data['isSoldOut'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'brand': brand,
      'price': price,
      'oldPrice': oldPrice,
      'image': image,
      'isNew': isNew,
      'badge': badge,
      'isSale': isSale,
      'color': color,
      'description': description,
      'rating': rating,
      'reviewCount': reviewCount,
      'category': category,
      'subCategory': subCategory,
      'sizes': sizes,
      'colors': colors,
      'isWishlisted': isWishlisted,
      'isSoldOut': isSoldOut,
      'isFeatured': isFeatured,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    double? price,
    double? oldPrice,
    String? image,
    bool? isNew,
    String? badge,
    bool? isSale,
    int? color,
    String? description,
    double? rating,
    int? reviewCount,
    String? category,
    String? subCategory,
    List<String>? sizes,
    List<int>? colors,
    bool? isWishlisted,
    bool? isSoldOut,
    bool? isFeatured,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      image: image ?? this.image,
      isNew: isNew ?? this.isNew,
      badge: badge ?? this.badge,
      isSale: isSale ?? this.isSale,
      color: color ?? this.color,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      isSoldOut: isSoldOut ?? this.isSoldOut,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  String get formattedPrice => 'Rs. ${price.toStringAsFixed(0)}';
  String? get formattedOldPrice =>
      oldPrice != null ? 'Rs. ${oldPrice!.toStringAsFixed(0)}' : null;
}
