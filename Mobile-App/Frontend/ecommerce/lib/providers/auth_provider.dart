// lib/providers/auth_provider.dart
// State management for authentication using the Provider pattern
// Notifies widgets when auth state changes (login, logout, loading)

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Provides authentication state to the widget tree
/// Widgets can listen to changes using Provider.of or Consumer
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;           // Currently logged-in user (null if logged out)
  bool _isLoading = false; // True while an auth operation is in progress
  String? _error;         // Error message from the last failed operation

  // ── Getters ───────────────────────────────────────────────────

  /// The currently authenticated user, or null
  User? get user => _user;

  /// Whether an auth operation (login/register) is in progress
  bool get isLoading => _isLoading;

  /// Error message from the last failed operation
  String? get error => _error;

  /// Whether a user is currently logged in
  bool get isLoggedIn => _user != null;

  /// Whether the current user is a supplier
  bool get isSupplier => _user?.isSupplier ?? false;

  // ── Init ──────────────────────────────────────────────────────

  /// Checks for a saved session on app startup
  /// Call this in main.dart or splash screen to auto-login
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Try to load a saved user from SharedPreferences
      final savedUser = await _authService.getSavedUser();
      if (savedUser != null) {
        _user = savedUser;
      }
    } catch (e) {
      // Silently fail - user will just need to log in
      _user = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Login ─────────────────────────────────────────────────────

  /// Attempts to log in with the provided credentials
  /// Returns true on success, false on failure
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.login(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception:', '').trim();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Register ──────────────────────────────────────────────────

  /// Registers a new user account
  /// Returns true on success, false on failure
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String userType,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        userType: userType,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception:', '').trim();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────

  /// Logs out the current user and clears all auth state
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _error = null;
    notifyListeners();
  }

  /// Clears any error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
