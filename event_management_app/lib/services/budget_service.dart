import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/budget_item.dart';

/// Handles Firestore reads/writes for the budget feature.
/// Line items live at: users/{uid}/budgetItems/{itemId}
/// The overall budget cap lives on the user doc itself: users/{uid}.budgetCap
class BudgetService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  BudgetService({required this.uid});

  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> get _itemsRef =>
      _userRef.collection('budgetItems');

  Stream<List<BudgetItem>> streamItems() {
    return _itemsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => BudgetItem.fromDoc(d)).toList());
  }

  /// Emits the overall budget cap (0 if not yet set).
  Stream<double> streamBudgetCap() {
    return _userRef.snapshots().map((doc) {
      final data = doc.data();
      final cap = data?['budgetCap'];
      return (cap ?? 0).toDouble();
    });
  }

  Future<void> setBudgetCap(double cap) {
    return _userRef.set({'budgetCap': cap}, SetOptions(merge: true));
  }

  Future<void> addItem(BudgetItem item) {
    return _itemsRef.doc(item.id).set(item.toMap());
  }

  Future<void> updateItem(BudgetItem item) {
    return _itemsRef.doc(item.id).update(item.toMap());
  }

  Future<void> deleteItem(String itemId) {
    return _itemsRef.doc(itemId).delete();
  }
}
