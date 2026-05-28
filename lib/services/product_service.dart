import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../utils/error_handler.dart';

class ProductService {
  final FirebaseFirestore _firestore;
  final String _collection = 'products';

  ProductService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<Product>> getProducts({String? category}) async {
    try {
      Query query = _firestore.collection(_collection);
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      final snapshot = await query.get();
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<Product> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(productId).get();
      if (!doc.exists) {
        throw FirebaseException(
          code: 'not-found',
          message: 'Product not found',
          plugin: 'firestore',
        );
      }
      return Product.fromFirestore(doc);
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<List<Product>> getFeaturedProducts() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('isFeatured', isEqualTo: true)
          .limit(10)
          .get();
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('name')
          .startAt([query])
          .endAt([query + '\uf8ff'])
          .limit(20)
          .get();
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Stream<List<Product>> streamProducts({String? category}) {
    Query query = _firestore.collection(_collection);
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(),
    );
  }
}
