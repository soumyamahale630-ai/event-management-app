import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/budget_item.dart';
import '../services/budget_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _service;
  StreamSubscription<List<BudgetItem>>? _itemsSub;
  StreamSubscription<double>? _capSub;

  List<BudgetItem> _items = [];
  double _budgetCap = 0;
  bool _loading = true;

  BudgetProvider({required BudgetService service}) : _service = service {
    _itemsSub = _service.streamItems().listen((list) {
      _items = list;
      _loading = false;
      notifyListeners();
    });
    _capSub = _service.streamBudgetCap().listen((cap) {
      _budgetCap = cap;
      notifyListeners();
    });
  }

  bool get isLoading => _loading;
  List<BudgetItem> get items => _items;
  double get budgetCap => _budgetCap;

  /// Sum of estimated costs across all line items.
  double get totalEstimated =>
      _items.fold(0.0, (sum, i) => sum + i.estimatedCost);

  /// Sum of actual (recorded) costs — falls back to estimate if unpaid/unset.
  double get totalCommitted =>
      _items.fold(0.0, (sum, i) => sum + i.effectiveCost);

  /// Sum of costs actually marked as paid.
  double get totalPaid =>
      _items.where((i) => i.paid).fold(0.0, (sum, i) => sum + i.effectiveCost);

  double get remaining => _budgetCap - totalCommitted;

  /// 0.0-1.0+ fraction of budget committed (can exceed 1.0 if over budget).
  double get percentUsed =>
      _budgetCap <= 0 ? 0 : (totalCommitted / _budgetCap);

  bool get isOverBudget => _budgetCap > 0 && totalCommitted > _budgetCap;

  /// Committed cost grouped by category, for a breakdown view.
  Map<String, double> get byCategory {
    final map = <String, double>{};
    for (final item in _items) {
      map[item.category] = (map[item.category] ?? 0) + item.effectiveCost;
    }
    return map;
  }

  Future<void> setBudgetCap(double cap) => _service.setBudgetCap(cap);

  Future<void> addItem({
    required String title,
    required String category,
    required double estimatedCost,
    required double actualCost,
    required bool paid,
    String? vendorId,
    required String notes,
  }) {
    final item = BudgetItem(
      id: const Uuid().v4(),
      title: title,
      category: category,
      estimatedCost: estimatedCost,
      actualCost: actualCost,
      paid: paid,
      vendorId: vendorId,
      notes: notes,
      createdAt: DateTime.now(),
    );
    return _service.addItem(item);
  }

  Future<void> updateItem(BudgetItem item) => _service.updateItem(item);

  Future<void> deleteItem(String itemId) => _service.deleteItem(itemId);

  @override
  void dispose() {
    _itemsSub?.cancel();
    _capSub?.cancel();
    super.dispose();
  }
}
