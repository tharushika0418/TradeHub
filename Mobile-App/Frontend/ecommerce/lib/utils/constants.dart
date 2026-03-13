// lib/utils/constants.dart
// Contains all app-wide constants like API URLs, category lists, and color values

/// Base URL for the backend API server
/// Change this to your deployed server URL when going to production
const String apiBaseUrl = 'http://10.0.2.2:5000/api'; // Android emulator localhost

/// List of product categories matching the backend enum values
const List<String> productCategories = [
  'Electronics',
  'Fashion',
  'Home & Garden',
  'Sports',
  'Automotive',
  'Beauty',
  'Books',
  'Toys',
  'Health',
  'Industrial',
  'Food & Beverage',
  'Office Supplies',
  'Jewelry',
  'Musical Instruments',
  'Pet Supplies',
  'Travel',
  'Art & Crafts',
  'Baby Products',
  'Outdoor',
  'Tools',
];

/// Icons mapped to each product category for visual display
const Map<String, int> categoryIcons = {
  'Electronics': 0xe1a5,      // Icons.devices
  'Fashion': 0xe082,          // Icons.checkroom
  'Home & Garden': 0xe318,    // Icons.home
  'Sports': 0xe57f,           // Icons.sports
  'Automotive': 0xe1d7,       // Icons.directions_car
  'Beauty': 0xe566,           // Icons.spa
  'Books': 0xe035,            // Icons.book
  'Toys': 0xf015,             // Icons.toys
  'Health': 0xe3e7,           // Icons.local_hospital
  'Industrial': 0xe28c,       // Icons.factory
  'Food & Beverage': 0xe532,  // Icons.restaurant
  'Office Supplies': 0xe0e0,  // Icons.business_center
  'Jewelry': 0xe1a9,          // Icons.diamond
  'Musical Instruments': 0xe405, // Icons.music_note
  'Pet Supplies': 0xe53a,     // Icons.pets
  'Travel': 0xe195,           // Icons.flight
  'Art & Crafts': 0xe40a,     // Icons.palette
  'Baby Products': 0xe06d,    // Icons.child_care
  'Outdoor': 0xf06f6,         // Icons.park
  'Tools': 0xe0ce,            // Icons.build
};

/// Payment method options for checkout
const List<String> paymentMethods = [
  'credit_card',
  'debit_card',
  'paypal',
  'bank_transfer',
  'cash_on_delivery',
];

/// Human-readable labels for payment methods
const Map<String, String> paymentMethodLabels = {
  'credit_card': 'Credit Card',
  'debit_card': 'Debit Card',
  'paypal': 'PayPal',
  'bank_transfer': 'Bank Transfer',
  'cash_on_delivery': 'Cash on Delivery',
};

/// Order status values matching the backend enum
const List<String> orderStatuses = [
  'pending',
  'confirmed',
  'processing',
  'shipped',
  'delivered',
  'cancelled',
  'refunded',
];
