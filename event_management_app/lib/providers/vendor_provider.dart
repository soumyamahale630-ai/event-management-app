import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/vendor.dart';
import '../services/vendor_service.dart';

class VendorProvider extends ChangeNotifier {
  final VendorService _service;
  StreamSubscription<List<Vendor>>? _sub;

  List<Vendor> _vendors = [];
  VendorCategory? _filterCategory;
  String _searchQuery = '';
  bool _loading = true;

  VendorProvider({required VendorService service}) : _service = service {
    _listen();
  }

  bool get isLoading => _loading;

  List<Vendor> get vendors {
    return _vendors.where((v) {
      final matchesCategory =
          _filterCategory == null || v.category == _filterCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          v.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          v.contactPerson.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  VendorCategory? get filterCategory => _filterCategory;

  void _listen() {
    _sub = _service.streamVendors().listen((list) {
      _vendors = list;
      _loading = false;
      notifyListeners();
    }, onError: (_) {
      _loading = false;
      notifyListeners();
    });
  }

  void setFilterCategory(VendorCategory? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addVendor({
    required String name,
    required VendorCategory category,
    required String contactPerson,
    required String phone,
    required String email,
    required String address,
    required double price,
    required double rating,
    required String notes,
  }) {
    final vendor = Vendor(
      id: const Uuid().v4(),
      name: name,
      category: category,
      contactPerson: contactPerson,
      phone: phone,
      email: email,
      address: address,
      price: price,
      rating: rating,
      notes: notes,
      createdAt: DateTime.now(),
    );
    return _service.addVendor(vendor);
  }

  Future<void> updateVendor(Vendor vendor) {
    return _service.updateVendor(vendor);
  }

  Future<void> deleteVendor(String vendorId) {
    return _service.deleteVendor(vendorId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
