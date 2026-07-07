import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/quotation.dart';
import '../services/quotation_service.dart';

class QuotationProvider extends ChangeNotifier {
  final QuotationService _service;
  StreamSubscription<List<Quotation>>? _sub;

  List<Quotation> _quotations = [];
  bool _loading = true;

  QuotationProvider({required QuotationService service}) : _service = service {
    _sub = _service.streamQuotations().listen((list) {
      _quotations = list;
      _loading = false;
      notifyListeners();
    });
  }

  bool get isLoading => _loading;
  List<Quotation> get quotations => _quotations;

  Future<void> saveQuotation(Quotation quotation) => _service.saveQuotation(quotation);

  Future<void> deleteQuotation(String id) => _service.deleteQuotation(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
