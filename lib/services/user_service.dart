import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/error_handler.dart';

class UserService {
  final FirebaseFirestore _firestore;
  final String _collection = 'users';

  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<UserModel> getUser(String userId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(userId).get();
      if (!doc.exists) {
        throw FirebaseException(
          code: 'not-found',
          message: 'User not found',
          plugin: 'firestore',
        );
      }
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(user.id)
          .update(user.toFirestore());
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Stream<UserModel> streamUser(String userId) {
    return _firestore.collection(_collection).doc(userId).snapshots().map(
      (doc) {
        if (!doc.exists) {
          throw FirebaseException(
            code: 'not-found',
            message: 'User not found',
            plugin: 'firestore',
          );
        }
        return UserModel.fromFirestore(doc);
      },
    );
  }
}
