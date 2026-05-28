import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/wishlist.dart';
import '../utils/error_handler.dart';

class WishlistService {
  final FirebaseFirestore _firestore;
  final String _collection = 'wishlists';

  WishlistService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<Product>> getWishlistProducts(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      final productIds =
          snapshot.docs.map((doc) => doc['productId'] as String).toList();

      if (productIds.isEmpty) return [];

      final products = <Product>[];
      final productDocs = await _firestore
          .collection('products')
          .where(FieldPath.documentId, whereIn: productIds)
          .get();

      for (final doc in productDocs.docs) {
        products.add(Product.fromFirestore(doc));
      }
      return products;
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Stream<List<String>> streamWishlistProductIds(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => doc['productId'] as String).toList(),
        );
  }

  Future<bool> isWishlisted(String userId, String productId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> toggleWishlist({
    required String userId,
    required String productId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.delete();
      } else {
        final wishlist = Wishlist(
          id: '',
          userId: userId,
          productId: productId,
          createdAt: DateTime.now(),
        );
        final data = wishlist.toFirestore();
        data.remove('id');
        await _firestore.collection(_collection).add(data);
      }
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('productId', isEqualTo: productId)
          .get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }
}
