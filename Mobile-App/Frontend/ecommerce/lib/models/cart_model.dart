// lib/models/cart_model.dart
// Data model representing the shopping cart and its items
// Maps to the backend Cart mongoose model

import 'product_model.dart';

/// Represents a single item in the shopping cart
class CartItem {
  final String productId;     // Reference to the product
  final Product? product;     // Full product data (when populated)
  final String productName;   // Product name for quick display
  final String productImage;  // Product image URL
  final double price;         // Price per unit at time of adding
  int quantity;               // Quantity in cart (mutable for updates)

  CartItem({
    required this.productId,
    this.product,
    required this.productName,
    required this.productImage,
    required this.price,
    this.quantity = 1,
  });

  /// Total price for this cart item (price × quantity)
  double get totalPrice => price * quantity;

  /// Creates a CartItem from JSON data received from the API
  factory CartItem.fromJson(Map<String, dynamic> json) {
    // The product field can be either a string (ID) or an object (populated)
    final productData = json['product'];
    Product? product;
    String productId = '';
    String productName = '';
    String productImage = '';

    if (productData is Map<String, dynamic>) {
      // Product is populated with full data
      product = Product.fromJson(productData);
      productId = product.id;
      productName = product.name;
      productImage = product.primaryImage;
    } else if (productData is String) {
      // Product is just an ID string
      productId = productData;
    }

    return CartItem(
      productId: productId,
      product: product,
      productName: json['productName'] ?? productName,
      productImage: json['productImage'] ?? productImage,
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  /// Converts the cart item to JSON for sending to the API
  Map<String, dynamic> toJson() {
    return {
      'product': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'quantity': quantity,
    };
  }
}

/// Main Cart model - holds all items and totals
class Cart {
  final String? id;              // Cart ID from the database
  final List<CartItem> items;    // List of cart items
  final double totalAmount;      // Computed total price
  final int totalItems;          // Computed total item count
  final String currency;         // Currency code

  Cart({
    this.id,
    this.items = const [],
    this.totalAmount = 0,
    this.totalItems = 0,
    this.currency = 'USD',
  });

  /// Check if the cart is empty
  bool get isEmpty => items.isEmpty;

  /// Number of distinct products in the cart
  int get itemCount => items.length;

  /// Calculate total from items (client-side computation)
  double get computedTotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  /// Creates a Cart from JSON data received from the API
  factory Cart.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List?)
            ?.map((item) => CartItem.fromJson(item))
            .toList() ??
        [];

    return Cart(
      id: json['_id'] ?? json['id'],
      items: itemsList,
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      totalItems: json['totalItems'] ?? 0,
      currency: json['currency'] ?? 'USD',
    );
  }
}
