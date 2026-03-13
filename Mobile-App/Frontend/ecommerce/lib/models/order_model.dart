// lib/models/order_model.dart
// Data model representing an order in the TradeHub app
// Maps to the backend Order mongoose model

/// Represents a shipping or billing address
class ShippingAddress {
  final String firstName;
  final String lastName;
  final String address;
  final String? address2;   // Optional second address line
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final String phone;

  ShippingAddress({
    required this.firstName,
    required this.lastName,
    required this.address,
    this.address2,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    required this.phone,
  });

  /// Full name of the recipient
  String get fullName => '$firstName $lastName';

  /// Full formatted address string for display
  String get formattedAddress =>
      '$address${address2 != null ? ', $address2' : ''}\n$city, $state $zipCode\n$country';

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      address: json['address'] ?? json['street'] ?? '',
      address2: json['address2'],
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'address': address,
      'address2': address2,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
      'phone': phone,
    };
  }
}

/// Represents a single item in an order
class OrderItem {
  final String productId;
  final String productName;
  final String? productImage;
  final String? category;
  final int quantity;
  final double price;
  final String? supplierId;

  OrderItem({
    required this.productId,
    required this.productName,
    this.productImage,
    this.category,
    required this.quantity,
    required this.price,
    this.supplierId,
  });

  /// Total price for this order item
  double get totalPrice => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    // Product can be a string (ID) or object (populated)
    final productData = json['product'];
    String productId = '';
    String productName = '';
    String? productImage;
    String? category;

    if (productData is Map<String, dynamic>) {
      productId = productData['_id'] ?? productData['id'] ?? '';
      productName = productData['name'] ?? '';
      productImage = (productData['images'] as List?)?.isNotEmpty == true
          ? productData['images'][0]
          : null;
      category = productData['category'];
    } else if (productData is String) {
      productId = productData;
    }

    return OrderItem(
      productId: productId,
      productName: json['productName'] ?? productName,
      productImage: productImage,
      category: category,
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      supplierId: json['supplier'] is String
          ? json['supplier']
          : json['supplier']?['_id'],
    );
  }
}

/// Represents a timeline event for order tracking
class TimelineEvent {
  final String status;      // 'pending', 'confirmed', 'shipped', etc.
  final DateTime timestamp; // When the status change occurred
  final String? note;       // Optional description of the event

  TimelineEvent({
    required this.status,
    required this.timestamp,
    this.note,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      status: json['status'] ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
      note: json['note'],
    );
  }
}

/// Main Order model - holds complete order information
class Order {
  final String id;
  final String orderNumber;          // Unique order number (e.g., TH1234ABCD)
  final String buyerId;              // Reference to the buyer user
  final List<OrderItem> items;       // Ordered items
  final ShippingAddress shippingAddress;
  final ShippingAddress billingAddress;
  final String paymentMethod;        // 'credit_card', 'paypal', etc.
  final String orderStatus;          // Current order status
  final String paymentStatus;        // 'pending', 'paid', 'failed', etc.
  final double subtotal;             // Sum of items before extras
  final double shippingCost;         // Shipping fee
  final double tax;                  // Tax amount
  final double discount;             // Applied discount
  final double totalAmount;          // Final total
  final String currency;             // Currency code
  final String? notes;               // Optional order notes
  final List<TimelineEvent> timeline; // Status change history
  final String? trackingNumber;      // Shipping tracking number
  final DateTime? createdAt;         // Order placement date
  final DateTime? estimatedDelivery; // Expected delivery date

  Order({
    required this.id,
    required this.orderNumber,
    required this.buyerId,
    required this.items,
    required this.shippingAddress,
    required this.billingAddress,
    required this.paymentMethod,
    this.orderStatus = 'pending',
    this.paymentStatus = 'pending',
    required this.subtotal,
    this.shippingCost = 0,
    this.tax = 0,
    this.discount = 0,
    required this.totalAmount,
    this.currency = 'USD',
    this.notes,
    this.timeline = const [],
    this.trackingNumber,
    this.createdAt,
    this.estimatedDelivery,
  });

  /// Formatted total with dollar sign
  String get formattedTotal => '\$${totalAmount.toStringAsFixed(2)}';

  /// Creates an Order from JSON data received from the API
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] ?? json['id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      buyerId: json['buyer'] is String
          ? json['buyer']
          : json['buyer']?['_id'] ?? '',
      items: (json['items'] as List?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      shippingAddress: ShippingAddress.fromJson(
          json['shippingAddress'] ?? {}),
      billingAddress: ShippingAddress.fromJson(
          json['billingAddress'] ?? {}),
      paymentMethod: json['paymentMethod'] ?? 'credit_card',
      orderStatus: json['orderStatus'] ?? 'pending',
      paymentStatus: json['paymentStatus'] ?? 'pending',
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      shippingCost: (json['shippingCost'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      notes: json['notes'],
      timeline: (json['timeline'] as List?)
              ?.map((event) => TimelineEvent.fromJson(event))
              .toList() ??
          [],
      trackingNumber: json['trackingNumber'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      estimatedDelivery: json['estimatedDeliveryDate'] != null
          ? DateTime.tryParse(json['estimatedDeliveryDate'])
          : null,
    );
  }
}
