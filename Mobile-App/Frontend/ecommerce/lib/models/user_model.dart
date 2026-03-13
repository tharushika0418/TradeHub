// lib/models/user_model.dart
// Data model representing a user (buyer or supplier) in the TradeHub app
// Maps to the backend User mongoose model

/// Represents the user's profile information
class UserProfile {
  final String? avatar;    // Profile picture URL
  final String? phone;     // Contact phone number
  final String? company;   // Company/business name
  final String? website;   // Company website URL
  final UserAddress? address; // Physical address
  final String? bio;       // Short biography

  UserProfile({
    this.avatar,
    this.phone,
    this.company,
    this.website,
    this.address,
    this.bio,
  });

  /// Creates a UserProfile from JSON data received from the API
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      avatar: json['avatar'],
      phone: json['phone'],
      company: json['company'],
      website: json['website'],
      address: json['address'] != null
          ? UserAddress.fromJson(json['address'])
          : null,
      bio: json['bio'],
    );
  }

  /// Converts the profile to JSON for sending to the API
  Map<String, dynamic> toJson() {
    return {
      'avatar': avatar,
      'phone': phone,
      'company': company,
      'website': website,
      'address': address?.toJson(),
      'bio': bio,
    };
  }
}

/// Represents a physical address for the user
class UserAddress {
  final String? street;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? country;

  UserAddress({
    this.street,
    this.city,
    this.state,
    this.zipCode,
    this.country,
  });

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      street: json['street'],
      city: json['city'],
      state: json['state'],
      zipCode: json['zipCode'],
      country: json['country'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    };
  }
}

/// Main User model - stores all user information
class User {
  final String id;            // MongoDB ObjectId
  final String firstName;     // User's first name
  final String lastName;      // User's last name
  final String email;         // Login email
  final String userType;      // 'buyer' or 'supplier'
  final UserProfile? profile; // Optional profile details
  final String status;        // 'active', 'inactive', 'suspended', 'pending'
  final DateTime? createdAt;  // Account creation date
  final DateTime? lastLogin;  // Last login timestamp

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userType,
    this.profile,
    this.status = 'active',
    this.createdAt,
    this.lastLogin,
  });

  /// Full display name combining first and last name
  String get fullName => '$firstName $lastName';

  /// Check if user is a supplier/seller
  bool get isSupplier => userType == 'supplier';

  /// Check if user is a buyer
  bool get isBuyer => userType == 'buyer';

  /// Creates a User from JSON data received from the API
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      userType: json['userType'] ?? 'buyer',
      profile: json['profile'] != null
          ? UserProfile.fromJson(json['profile'])
          : null,
      status: json['status'] ?? 'active',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      lastLogin: json['lastLogin'] != null
          ? DateTime.tryParse(json['lastLogin'])
          : null,
    );
  }

  /// Converts the user to JSON for sending to the API
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'userType': userType,
      'profile': profile?.toJson(),
      'status': status,
    };
  }
}
