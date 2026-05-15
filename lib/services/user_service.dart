import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveShippingInfo({
    required String uid,
    required String fullName,
    required String phoneNumber,
    required String address,
  }) async {
    await _db.collection('users').doc(uid).update({
      'shippingFullName':  fullName,
      'shippingPhone':     phoneNumber,
      'shippingAddress':   address,
      'updatedAt':         FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, String>> getShippingInfo(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return {};

      final data = doc.data() as Map<String, dynamic>;
      return {
        'fullName':    data['shippingFullName'] ?? '',
        'phoneNumber': data['shippingPhone']    ?? '',
        'address':     data['shippingAddress']  ?? '',
      };
    } catch (e) {
      return {};
    }
  }
}