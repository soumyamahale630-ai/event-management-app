import 'package:cloud_firestore/cloud_firestore.dart';

/// Categories a vendor can belong to. Extend as needed.
enum VendorCategory {
  catering,
  photography,
  decoration,
  venue,
  music,
  makeup,
  transport,
  other,
}

VendorCategory vendorCategoryFromString(String value) {
  return VendorCategory.values.firstWhere(
    (e) => e.name == value,
    orElse: () => VendorCategory.other,
  );
}

class Vendor {
  final String id;
  final String name;
  final VendorCategory category;
  final String contactPerson;
  final String phone;
  final String email;
  final String address;
  final double price; // base/quoted price for this vendor's service
  final double rating; // 0-5
  final String notes;
  final DateTime createdAt;

  Vendor({
    required this.id,
    required this.name,
    required this.category,
    required this.contactPerson,
    required this.phone,
    required this.email,
    required this.address,
    required this.price,
    required this.rating,
    required this.notes,
    required this.createdAt,
  });

  Vendor copyWith({
    String? name,
    VendorCategory? category,
    String? contactPerson,
    String? phone,
    String? email,
    String? address,
    double? price,
    double? rating,
    String? notes,
  }) {
    return Vendor(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      contactPerson: contactPerson ?? this.contactPerson,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category.name,
      'contactPerson': contactPerson,
      'phone': phone,
      'email': email,
      'address': address,
      'price': price,
      'rating': rating,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Vendor.fromMap(String id, Map<String, dynamic> map) {
    return Vendor(
      id: id,
      name: map['name'] ?? '',
      category: vendorCategoryFromString(map['category'] ?? 'other'),
      contactPerson: map['contactPerson'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      rating: (map['rating'] ?? 0).toDouble(),
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] is Timestamp)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory Vendor.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Vendor.fromMap(doc.id, doc.data() ?? {});
  }
}
