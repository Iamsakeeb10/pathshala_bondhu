import 'package:flutter/material.dart';

import '../data/models/fees_models.dart';
import '../data/services/fees_service.dart';

/// Fees provider - NO caching
class FeesProvider extends ChangeNotifier {
  final FeesService _service;

  FeesResponse? _data;
  bool _isLoading = false;
  String? _errorMessage;
  int _selectedYear = DateTime.now().year;
  int _requestId = 0;

  FeesProvider() : _service = FeesService();

  FeesResponse? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _data != null;
  bool get isEmpty => _data != null && _data!.childrenFees.isEmpty;
  int get selectedYear => _selectedYear;

  Future<void> fetchFees() async {
    final requestId = ++_requestId;
    final year = _selectedYear;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getFees(year: year.toString());
      if (requestId != _requestId) return;
      _data = result;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (requestId != _requestId) return;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  void setYear(int year) {
    if (_selectedYear != year) {
      _selectedYear = year;
      _data = null;
      _errorMessage = null;
      notifyListeners();
      fetchFees();
    }
  }

  Future<void> retry() async {
    await fetchFees();
  }

  /// Reset provider state (call on logout)
  void reset() {
    _requestId++;
    _data = null;
    _isLoading = false;
    _errorMessage = null;
    _selectedYear = DateTime.now().year;
    notifyListeners();
  }
}
