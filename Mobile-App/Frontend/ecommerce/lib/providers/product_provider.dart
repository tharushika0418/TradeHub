// lib/providers/product_provider.dart
// State management for products: fetching, filtering, searching
// Used on Products page, Welcome page, and Search page

import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

/// Provides product data and filtering state to the widget tree
class ProductProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<Product> _products = [];       // All fetched products
  List<Product> _searchResults = [];  // Search results
  bool _isLoading = false;            // Loading state
  String? _error;                     // Last error message
  String _selectedCategory = 'All';   // Active category filter
  String _sortBy = 'createdAt';       // Sort field
  String _searchQuery = '';           // Current search query

  // ── Getters ───────────────────────────────────────────────────

  /// All products (unfiltered)
  List<Product> get products => _products;

  /// Products filtered by the selected category
  List<Product> get filteredProducts {
    if (_selectedCategory == 'All') return _products;
    return _products
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  /// Search results
  List<Product> get searchResults => _searchResults;

  /// Whether products are being loaded
  bool get isLoading => _isLoading;

  /// Last error message
  String? get error => _error;

  /// Currently selected category filter
  String get selectedCategory => _selectedCategory;

  /// Current sort field
  String get sortBy => _sortBy;

  /// Current search query
  String get searchQuery => _searchQuery;

  // ── Fetch Products ────────────────────────────────────────────

  /// Fetches all products from the API
  /// [category] - Optional category filter
  /// [sort] - Sort field (default: createdAt)
  Future<void> fetchProducts({String? category, String? sort}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Build query parameters
      final queryParams = <String, String>{};
      if (category != null && category != 'All') {
        queryParams['category'] = category;
      }
      if (sort != null) {
        queryParams['sortBy'] = sort;
      }

      final response = await _api.get('/products', queryParams: queryParams);

      // Parse the product list from the API response
      if (response['products'] != null) {
        _products = (response['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
      } else if (response is List) {
        _products =
            response.map((json) => Product.fromJson(json)).toList();
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Search ────────────────────────────────────────────────────

  /// Searches products by query string
  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('/search/products', queryParams: {'q': query});

      if (response['products'] != null) {
        _searchResults = (response['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Filters ───────────────────────────────────────────────────

  /// Sets the active category filter and refreshes the product list
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Sets the sort field
  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }

  /// Clears all filters and search
  void clearFilters() {
    _selectedCategory = 'All';
    _sortBy = 'createdAt';
    _searchQuery = '';
    _searchResults = [];
    notifyListeners();
  }
}
