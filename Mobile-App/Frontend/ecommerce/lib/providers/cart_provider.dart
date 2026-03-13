// lib/providers/cart_provider.dart
// State management for the shopping cart using Provider
// Supports both local cart (guest) and synced cart (logged-in user)

import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

/// Provides cart state to the widget tree
class CartProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<CartItem> _items = [];  // Current cart items
  bool _isLoading = false;      // Loading state for API calls
  String? _error;               // Last error message

  // ── Getters ───────────────────────────────────────────────────

  /// All items currently in the cart
  List<CartItem> get items => _items;

  /// Whether the cart is loading data
  bool get isLoading => _isLoading;

  /// Last error message
  String? get error => _error;

  /// Total number of items in cart (sum of quantities)
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  /// Number of distinct products in cart
  int get itemCount => _items.length;

  /// Total cart value
  double get totalAmount =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  /// Whether the cart has any items
  bool get isEmpty => _items.isEmpty;

  // ── API Methods ───────────────────────────────────────────────

  /// Fetches the cart from the backend API (for logged-in users)
  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('/cart');
      if (response['cart'] != null) {
        final cart = Cart.fromJson(response['cart']);
        _items = cart.items;
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Adds a product to the cart
  /// If the product already exists, its quantity is incremented
  Future<void> addToCart(Product product, {int quantity = 1}) async {
    // Check if product is already in cart
    final existingIndex =
        _items.indexWhere((item) => item.productId == product.id);

    if (existingIndex >= 0) {
      // Product exists - update quantity
      _items[existingIndex].quantity += quantity;
    } else {
      // New product - add to cart
      _items.add(CartItem(
        productId: product.id,
        product: product,
        productName: product.name,
        productImage: product.primaryImage,
        price: product.price,
        quantity: quantity,
      ));
    }
    notifyListeners();

    // Sync with backend API
    try {
      await _api.post('/cart/add', {
        'productId': product.id,
        'quantity': quantity,
      });
    } catch (e) {
      // Keep local state even if API sync fails
      _error = e.toString();
    }
  }

  /// Updates the quantity of a specific cart item
  void updateQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      // Remove the item if quantity is zero or negative
      removeItem(productId);
      return;
    }

    final index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      _items[index].quantity = newQuantity;
      notifyListeners();

      // Sync with backend
      _api.put('/cart/update', {
        'productId': productId,
        'quantity': newQuantity,
      }).catchError((e) => _error = e.toString());
    }
  }

  /// Removes a specific item from the cart
  void removeItem(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();

    // Sync with backend
    _api.delete('/cart/remove/$productId').catchError(
        (e) => _error = e.toString());
  }

  /// Clears all items from the cart
  void clearCart() {
    _items.clear();
    notifyListeners();

    // Sync with backend
    _api.delete('/cart/clear').catchError(
        (e) => _error = e.toString());
  }
}
