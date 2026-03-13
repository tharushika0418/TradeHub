// lib/services/auth_service.dart
// Handles authentication operations: login, register, logout, and token management
// Uses SharedPreferences to persist the JWT token and user data locally

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

/// Service class for authentication operations
class AuthService {
  final ApiService _api = ApiService();

  // Keys used for storing data in SharedPreferences
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // ── Authentication Methods ────────────────────────────────────

  /// Logs in the user with email and password
  /// Returns the User object on success, throws Exception on failure
  Future<User> login(String email, String password) async {
    // Call the backend login API
    final response = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });

    // Extract token and user data from response
    final token = response['token'];
    final userData = response['user'];

    if (token == null || userData == null) {
      throw Exception('Invalid response from server');
    }

    // Save token and user data locally
    await _saveToken(token);
    await _saveUserData(userData);

    return User.fromJson(userData);
  }

  /// Registers a new user account
  /// [userType] should be 'buyer' or 'supplier'
  Future<User> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String userType,
  }) async {
    final response = await _api.post('/auth/register', {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
      'confirmPassword': password, // Send duplicate password as it is validated on frontend
      'userType': userType,
    });

    final token = response['token'];
    final userData = response['user'];

    if (token == null || userData == null) {
      throw Exception('Invalid response from server');
    }

    await _saveToken(token);
    await _saveUserData(userData);

    return User.fromJson(userData);
  }

  /// Logs out the user by clearing stored token and user data
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // ── Token Management ──────────────────────────────────────────

  /// Checks if the user has a valid stored token (i.e., is logged in)
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tokenKey);
  }

  /// Retrieves the stored JWT token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Retrieves the stored user data from SharedPreferences
  /// Returns null if no user data is stored
  Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return User.fromJson(jsonDecode(userData));
    }
    return null;
  }

  // ── Private Helpers ───────────────────────────────────────────

  /// Saves the JWT token to SharedPreferences
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Saves the user data as JSON string to SharedPreferences
  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }
}
