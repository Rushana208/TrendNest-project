import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/error_handler.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final String _usersCollection = 'users';

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _fetchUserDoc(cred.user!.uid);
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<UserModel> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final userModel = UserModel(
        id: uid,
        username: username.trim(),
        email: email.trim(),
      );
      await _firestore
          .collection(_usersCollection)
          .doc(uid)
          .set({
            ...userModel.toFirestore(),
            'uid': uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
      return userModel;
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<UserModel> _fetchUserDoc(String uid) async {
    final doc = await _firestore
        .collection(_usersCollection)
        .doc(uid)
        .get();
    if (!doc.exists) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'User data not found',
      );
    }
    return UserModel.fromFirestore(doc);
  }
}
