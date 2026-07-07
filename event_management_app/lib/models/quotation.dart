import 'package:cloud_firestore/cloud_firestore.dart';

/// A single line in a quotation, e.g. "Catering (150 guests)".
/// Kept as a plain embedded object (not a subcollection) since quotations
/// are point-in-time snapshots — editing a vendor later shouldn't silently
/// change a quote you already sent to a client.
class QuotationLineItem {
  final String title;
  final String category;
  final double quantity;
  final double unitPrice;

  QuotationLineItem({
    required this.title,
    required this.category,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory QuotationLineItem.fromMap(Map<String, dynamic> map) {
    return QuotationLineItem(
      title: map['title'] ?? '',
      category: map['category'] ?? 'other',
      quantity: (map['quantity'] ?? 1).toDouble(),
      unitPrice: (map['unitPrice'] ?? 0).toDouble(),
    );
  }
}

class Quotation {
  final String id;
  final String clientName;
  final String clientContact;
  final String eventType;
  final DateTime eventDate;
  final List<QuotationLineItem> items;
  final double taxPercent;
  final double discountPercent;
  final String notes;
  final DateTime createdAt;

  Quotation({
    required this.id,
    required this.clientName,
    required this.clientContact,
    required this.eventType,
    required this.eventDate,
    required this.items,
    required this.taxPercent,
    required this.discountPercent,
    required this.notes,
    required this.createdAt,
  });

  double get subtotal => items.fold(0.0, (sum, i) => sum + i.total);
  double get discountAmount => subtotal * (discountPercent / 100);
  double get taxableAmount => subtotal - discountAmount;
  double get taxAmount => taxableAmount * (taxPercent / 100);
  double get total => taxableAmount + taxAmount;

  Quotation copyWith({
    String? clientName,
    String? clientContact,
    String? eventType,
    DateTime? eventDate,
    List<QuotationLineItem>? items,
    double? taxPercent,
    double? discountPercent,
    String? notes,
  }) {
    return Quotation(
      id: id,
      clientName: clientName ?? this.clientName,
      clientContact: clientContact ?? this.clientContact,
      eventType: eventType ?? this.eventType,
      eventDate: eventDate ?? this.eventDate,
      items: items ?? this.items,
      taxPercent: taxPercent ?? this.taxPercent,
      discountPercent: discountPercent ?? this.discountPercent,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientName': clientName,
      'clientContact': clientContact,
      'eventType': eventType,
      'eventDate': Timestamp.fromDate(eventDate),
      'items': items.map((i) => i.toMap()).toList(),
      'taxPercent': taxPercent,
      'discountPercent': discountPercent,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Quotation.fromMap(String id, Map<String, dynamic> map) {
    return Quotation(
      id: id,
      clientName: map['clientName'] ?? '',
      clientContact: map['clientContact'] ?? '',
      eventType: map['eventType'] ?? '',
      eventDate: (map['eventDate'] is Timestamp)
          ? (map['eventDate'] as Timestamp).toDate()
          : DateTime.now(),
      items: ((map['items'] ?? []) as List)
          .map((e) => QuotationLineItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      taxPercent: (map['taxPercent'] ?? 0).toDouble(),
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory Quotation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Quotation.fromMap(doc.id, doc.data() ?? {});
  }
}
