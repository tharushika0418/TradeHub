// lib/models/product_model.dart
// Data model representing a product in the TradeHub marketplace
// Maps to the backend Product mongoose model

/// Represents a product's supplier info (populated from User reference)
class ProductSupplier {
  final String id;
  final String firstName;
  final String lastName;
  final String? company;

  ProductSupplier({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.company,
  });

  /// Display name for the supplier
  String get displayName => company ?? '$firstName $lastName';

  factory ProductSupplier.fromJson(Map<String, dynamic> json) {
    return ProductSupplier(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      company: json['profile']?['company'],
    );
  }
}

/// Represents a product specification (key-value pair)
class ProductSpec {
  final String name;   // e.g., "Weight", "Material"
  final String value;  // e.g., "500g", "Cotton"

  ProductSpec({required this.name, required this.value});

  factory ProductSpec.fromJson(Map<String, dynamic> json) {
    return ProductSpec(
      name: json['name'] ?? '',
      value: json['value'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'value': value};
}

/// Product rating information
class ProductRating {
  final double average;  // Average rating 0-5
  final int count;       // Number of ratings

  const ProductRating({this.average = 0, this.count = 0});

  factory ProductRating.fromJson(Map<String, dynamic> json) {
    return ProductRating(
      average: (json['average'] ?? 0).toDouble(),
      count: json['count'] ?? 0,
    );
  }
}

/// Main Product model - stores all product information
class Product {
  final String id;               // MongoDB ObjectId
  final String name;             // Product name
  final String description;      // Product description
  final String category;         // Category enum value
  final String? subcategory;     // Optional subcategory
  final double price;            // Product price
  final String currency;         // Currency code (default: USD)
  final int minOrderQuantity;    // Minimum order quantity
  final String unit;             // Unit of measurement
  final String? brand;           // Brand name
  final String? model;           // Model number
  final List<ProductSpec> specifications; // Product specifications
  final List<String> features;   // Product features list
  final List<String> images;     // Image URLs
  final int stock;               // Available stock
  final String status;           // 'active', 'inactive', 'draft', 'out_of_stock'
  final List<String> tags;       // Search tags
  final ProductSupplier? supplier; // Supplier who listed the product
  final ProductRating rating;    // Rating info
  final int views;               // View count
  final DateTime? createdAt;     // Listing date

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.subcategory,
    required this.price,
    this.currency = 'USD',
    this.minOrderQuantity = 1,
    this.unit = 'piece',
    this.brand,
    this.model,
    this.specifications = const [],
    this.features = const [],
    this.images = const [],
    this.stock = 0,
    this.status = 'active',
    this.tags = const [],
    this.supplier,
    this.rating = const ProductRating(),
    this.views = 0,
    this.createdAt,
  });

  /// Check if the product is available for purchase
  bool get isAvailable => status == 'active' && stock > 0;

  /// Formatted price string with currency symbol
  String get formattedPrice => '\$${ price.toStringAsFixed(2)}';

  /// First image URL or a placeholder
  String get primaryImage =>
      images.isNotEmpty ? images.first : 'https://via.placeholder.com/300';

  /// Creates a Product from JSON data received from the API
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      subcategory: json['subcategory'],
      price: (json['price'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      minOrderQuantity: json['minOrderQuantity'] ?? 1,
      unit: json['unit'] ?? 'piece',
      brand: json['brand'],
      model: json['model'],
      specifications: (json['specifications'] as List?)
              ?.map((s) => ProductSpec.fromJson(s))
              .toList() ??
          [],
      features: List<String>.from(json['features'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      stock: json['stock'] ?? 0,
      status: json['status'] ?? 'active',
      tags: List<String>.from(json['tags'] ?? []),
      supplier: json['supplier'] != null && json['supplier'] is Map
          ? ProductSupplier.fromJson(json['supplier'])
          : null,
      rating: json['rating'] != null
          ? ProductRating.fromJson(json['rating'])
          : const ProductRating(),
      views: json['views'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  /// Converts the product to JSON (used for creating/editing products)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'subcategory': subcategory,
      'price': price,
      'currency': currency,
      'minOrderQuantity': minOrderQuantity,
      'unit': unit,
      'brand': brand,
      'model': model,
      'specifications': specifications.map((s) => s.toJson()).toList(),
      'features': features,
      'images': images,
      'stock': stock,
      'status': status,
      'tags': tags,
    };
  }
}
