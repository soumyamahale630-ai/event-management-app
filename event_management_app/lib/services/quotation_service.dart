import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quotation.dart';

/// Stores quotation snapshots at: users/{uid}/quotations/{quotationId}
/// Each saved quotation is immutable-ish history — regenerating its PDF
/// later always reproduces exactly what was quoted at save time.
class QuotationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  QuotationService({required this.uid});

  CollectionReference<Map<String, dynamic>> get _ref =>
      _db.collection('users').doc(uid).collection('quotations');

  Stream<List<Quotation>> streamQuotations() {
    return _ref
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Quotation.fromDoc(d)).toList());
  }

  Future<void> saveQuotation(Quotation quotation) {
    return _ref.doc(quotation.id).set(quotation.toMap());
  }

  Future<void> deleteQuotation(String id) {
    return _ref.doc(id).delete();
  }
}
