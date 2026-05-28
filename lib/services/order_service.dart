import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/order.dart';
import '../utils/error_handler.dart';

class OrderService {
  final FirebaseFirestore _firestore;
  final String _collection = 'orders';

  OrderService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<Order>> getUserOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Stream<List<Order>> streamUserOrders(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList(),
        );
  }

  Future<Order> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(orderId).get();
      if (!doc.exists) {
        throw FirebaseException(
          code: 'not-found',
          message: 'Order not found',
          plugin: 'firestore',
        );
      }
      return Order.fromFirestore(doc);
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<String> placeOrder(Order order) async {
    try {
      final docRef = await _firestore.collection(_collection).add(
        order.toFirestore(),
      );
      return docRef.id;
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      await _firestore.collection(_collection).doc(orderId).update(
        {'status': status},
      );
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }
}
