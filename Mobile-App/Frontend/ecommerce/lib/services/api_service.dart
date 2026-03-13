// lib/services/api_service.dart
// Central HTTP client for all API calls to the TradeHub backend
// Handles JWT token injection, error handling, and base URL configuration

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Singleton service for making HTTP requests to the backend API
class ApiService {
  // ── Private constructor for singleton pattern ──────────────────
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Retrieves the stored JWT token from SharedPreferences
  /// Returns null if the user is not logged in
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Builds the request headers, adding the JWT token if available
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    final headers = {
      'Content-Type': 'application/json',
    };
    // Add authorization header if token exists
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ── HTTP Methods ──────────────────────────────────────────────

  /// Performs a GET request to the given endpoint
  /// [endpoint] - API path like '/products' or '/cart'
  /// [queryParams] - Optional query parameters
  Future<dynamic> get(String endpoint,
      {Map<String, String>? queryParams}) async {
    try {
      // Build the URL with query parameters if provided
      final uri = Uri.parse('$apiBaseUrl$endpoint').replace(
        queryParameters: queryParams,
      );
      final headers = await _getHeaders();
      final response = await http.get(uri, headers: headers);
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Performs a POST request with a JSON body
  /// [endpoint] - API path
  /// [body] - Request body as a Map (will be JSON-encoded)
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$apiBaseUrl$endpoint');
      final headers = await _getHeaders();
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Performs a PUT request with a JSON body (for updates)
  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$apiBaseUrl$endpoint');
      final headers = await _getHeaders();
      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Performs a DELETE request
  Future<dynamic> delete(String endpoint) async {
    try {
      final uri = Uri.parse('$apiBaseUrl$endpoint');
      final headers = await _getHeaders();
      final response = await http.delete(uri, headers: headers);
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ── Response & Error Handling ─────────────────────────────────

  /// Processes the HTTP response and returns the decoded JSON body
  /// Throws an exception for non-success status codes
  dynamic _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body; // Success - return parsed JSON
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please log in again.');
    } else if (response.statusCode == 404) {
      throw Exception('Resource not found.');
    } else {
      // Extract error message from the API response
      final message = body['message'] ?? 'An error occurred';
      throw Exception(message);
    }
  }

  /// Converts raw exceptions to user-friendly error messages
  Exception _handleError(dynamic error) {
    if (error is Exception) return error;
    return Exception('Network error. Please check your connection.');
  }
}
