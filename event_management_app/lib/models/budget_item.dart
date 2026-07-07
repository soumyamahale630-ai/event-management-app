import 'package:cloud_firestore/cloud_firestore.dart';

/// A single line item in the event budget — e.g. "Catering deposit",
/// "Venue rental", "Photographer final payment". Can optionally be linked
/// to a Vendor by [vendorId] so costs stay in sync with vendor quotes.
class BudgetItem {
  final String id;
  final String title;
  final String category;
  final double estimatedCost;
  final double actualCost;
  final bool paid;
  final String? vendorId;
  final String notes;
  final DateTime createdAt;

  BudgetItem({
    required this.id,
    required this.title,
    required this.category,
    required this.estimatedCost,
    required this.actualCost,
    required this.paid,
    required this.notes,
    required this.createdAt,
    this.vendorId,
  });

  /// Actual cost if recorded, otherwise falls back to the estimate —
  /// useful for "money committed so far" calculations.
  double get effectiveCost => actualCost > 0 ? actualCost : estimatedCost;

  BudgetItem copyWith({
    String? title,
    String? category,
    double? estimatedCost,
    double? actualCost,
    bool? paid,
    String? vendorId,
    String? notes,
  }) {
    return BudgetItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      actualCost: actualCost ?? this.actualCost,
      paid: paid ?? this.paid,
      vendorId: vendorId ?? this.vendorId,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'estimatedCost': estimatedCost,
      'actualCost': actualCost,
      'paid': paid,
      'vendorId': vendorId,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BudgetItem.fromMap(String id, Map<String, dynamic> map) {
    return BudgetItem(
      id: id,
      title: map['title'] ?? '',
      category: map['category'] ?? 'other',
      estimatedCost: (map['estimatedCost'] ?? 0).toDouble(),
      actualCost: (map['actualCost'] ?? 0).toDouble(),
      paid: map['paid'] ?? false,
      vendorId: map['vendorId'],
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory BudgetItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return BudgetItem.fromMap(doc.id, doc.data() ?? {});
  }
}
