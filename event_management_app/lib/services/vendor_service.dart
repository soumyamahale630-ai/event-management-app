import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vendor.dart';

/// Handles all Firestore reads/writes for vendors.
/// Data is scoped per signed-in user at: users/{uid}/vendors/{vendorId}
class VendorService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  VendorService({required this.uid});

  CollectionReference<Map<String, dynamic>> get _vendorsRef =>
      _db.collection('users').doc(uid).collection('vendors');

  /// Real-time stream of all vendors, newest first.
  Stream<List<Vendor>> streamVendors() {
    return _vendorsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Vendor.fromDoc(d)).toList());
  }

  Future<void> addVendor(Vendor vendor) {
    return _vendorsRef.doc(vendor.id).set(vendor.toMap());
  }

  Future<void> updateVendor(Vendor vendor) {
    return _vendorsRef.doc(vendor.id).update(vendor.toMap());
  }

  Future<void> deleteVendor(String vendorId) {
    return _vendorsRef.doc(vendorId).delete();
  }
}
