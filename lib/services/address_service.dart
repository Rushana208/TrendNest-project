import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address.dart';
import '../utils/error_handler.dart';

class AddressService {
  final FirebaseFirestore _firestore;

  AddressService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference _userDoc(String userId) =>
      _firestore.collection('users').doc(userId);

  CollectionReference _addressesRef(String userId) =>
      _userDoc(userId).collection('addresses');

  Future<List<Address>> getUserAddresses(String userId) async {
    try {
      final snapshot = await _addressesRef(userId).get();
      return snapshot.docs.map((doc) => Address.fromFirestore(doc)).toList();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Stream<List<Address>> streamUserAddresses(String userId) {
    return _addressesRef(userId).snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => Address.fromFirestore(doc)).toList(),
    );
  }

  Future<String> addAddress(Address address) async {
    try {
      final docRef = await _addressesRef(address.userId).add(
        address.toFirestore(),
      );
      if (address.isDefault) {
        await _setAsDefault(docRef.id, address.userId);
      }
      return docRef.id;
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> updateAddress(Address address) async {
    try {
      await _addressesRef(address.userId)
          .doc(address.id)
          .update(address.toFirestore());
      if (address.isDefault) {
        await _setAsDefault(address.id, address.userId);
      }
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> deleteAddress(String addressId, String userId) async {
    try {
      await _addressesRef(userId).doc(addressId).delete();
    } catch (e) {
      throw ErrorHandler.categorize(e);
    }
  }

  Future<void> _setAsDefault(String addressId, String userId) async {
    final snapshot = await _addressesRef(userId).get();
    for (final doc in snapshot.docs) {
      await doc.reference.update({'isDefault': doc.id == addressId});
    }
  }
}
