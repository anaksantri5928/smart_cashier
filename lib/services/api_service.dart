import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Base URL for API - change this to your actual API endpoint
  // For testing, you can use http://localhost:3000/api
  static const String baseUrl = 'http://localhost:8000/api';

  static const String loginEndpoint = '/login/';
  static const String productsEndpoint = '/products/';
  static const String createProductEndpoint = '/products/create/';
  static const String transactionsEndpoint = '/transactions/';
  static const String payTransactionEndpoint = '/transactions/{id}/pay/';
  static const String topProductsEndpoint = '/ai/top-products/';

  // Login method
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    print('🔐 Starting login process for user: $username');

    try {
      final url = baseUrl + loginEndpoint;
      print('🌐 Making request to: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Login successful!');

        // Save token to shared preferences
        if (responseData.containsKey('token')) {
          await _saveToken(responseData['token']);
          print('💾 Token saved successfully');
        }

        return {'success': true, 'token': responseData['token']};
      } else {
        final errorData = jsonDecode(response.body);
        print('❌ Login failed: ${errorData['error'] ?? 'Login failed'}');
        return {
          'success': false,
          'error': errorData['error'] ?? 'Login failed',
        };
      }
    } catch (e) {
      print('🚨 Network error during login: $e');
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  // Save token to shared preferences
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    print('🔑 Token saved to SharedPreferences');
  }

  // Get stored token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    print(
      '🔍 Retrieved token: ${token != null ? token.substring(0, 20) + '...' : 'null'}',
    );
    return token;
  }

  // Clear token (for logout)
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    print('🗑️ Token cleared from SharedPreferences');
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final isLoggedIn = token != null && token.isNotEmpty;
    print('🔒 User login status: $isLoggedIn');
    return isLoggedIn;
  }

  // Get products
  static Future<List<Map<String, dynamic>>> getProducts() async {
    print('🛍️ Fetching products...');

    try {
      final token = await getToken();
      if (token == null) {
        print('❌ No token found, user not authenticated');
        return [];
      }

      final url = baseUrl + productsEndpoint;
      print('🌐 Making request to: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        final products = responseData
            .map((product) => product as Map<String, dynamic>)
            .toList();
        print('✅ Products fetched successfully: ${products.length} items');
        return products;
      } else {
        print('❌ Failed to fetch products: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('🚨 Network error while fetching products: $e');
      return [];
    }
  }

  // Create new product
  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required int price,
    required int stock,
  }) async {
    print('🛍️ Creating new product: $name');

    try {
      final token = await getToken();
      if (token == null) {
        print('❌ No token found, user not authenticated');
        return {'success': false, 'error': 'User not authenticated'};
      }

      final url = baseUrl + createProductEndpoint;
      print('🌐 Making request to: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'price': price, 'stock': stock}),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        print('✅ Product created successfully!');
        return {'success': true, 'product': responseData};
      } else {
        print('❌ Failed to create product: ${response.statusCode}');
        return {'success': false, 'error': 'Failed to create product'};
      }
    } catch (e) {
      print('🚨 Network error while creating product: $e');
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  // Create transaction
  static Future<Map<String, dynamic>> createTransaction({
    required List<Map<String, dynamic>> items,
  }) async {
    print('🛒 Creating new transaction with ${items.length} items');

    try {
      final token = await getToken();
      if (token == null) {
        print('❌ No token found, user not authenticated');
        return {'success': false, 'error': 'User not authenticated'};
      }

      final url = baseUrl + transactionsEndpoint;
      print('🌐 Making request to: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'items': items}),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        print('✅ Transaction created successfully!');
        return {'success': true, 'data': responseData};
      } else {
        final errorData = jsonDecode(response.body);
        String errorMessage = 'Failed to create transaction';
        if (errorData.containsKey('non_field_errors')) {
          errorMessage = (errorData['non_field_errors'] as List).join(', ');
        } else if (errorData.containsKey('error')) {
          errorMessage = errorData['error'];
        }
        print('❌ Failed to create transaction: $errorMessage');
        return {'success': false, 'error': errorMessage};
      }
    } catch (e) {
      print('🚨 Network error while creating transaction: $e');
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  // Pay transaction
  static Future<Map<String, dynamic>> payTransaction({
    required int transactionId,
    required int paid,
  }) async {
    print('💰 Paying transaction $transactionId with amount $paid');

    try {
      final token = await getToken();
      if (token == null) {
        print('❌ No token found, user not authenticated');
        return {'success': false, 'error': 'User not authenticated'};
      }

      final url = baseUrl + '/transactions/$transactionId/pay/';
      print('🌐 Making request to: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'paid': paid}),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Payment processed successfully!');
        return {'success': true, 'data': responseData};
      } else {
        final errorData = jsonDecode(response.body);
        String errorMessage = 'Failed to process payment';
        if (errorData.containsKey('error')) {
          errorMessage = errorData['error'];
        }
        print('❌ Failed to process payment: $errorMessage');
        return {'success': false, 'error': errorMessage};
      }
    } catch (e) {
      print('🚨 Network error while processing payment: $e');
      return {'success': false, 'error': 'Network error: $e'};
    }
  }

  // Get top selling products
  static Future<Map<String, dynamic>> getTopProducts({int days = 30}) async {
    print('📈 Fetching top products for the last $days days');

    try {
      final token = await getToken();
      if (token == null) {
        print('❌ No token found, user not authenticated');
        return {'success': false, 'error': 'User not authenticated'};
      }

      final url = '$baseUrl$topProductsEndpoint?days=$days';
      print('🌐 Making request to: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Top products fetched successfully!');
        return {'success': true, 'data': responseData};
      } else {
        print('❌ Failed to fetch top products: ${response.statusCode}');
        return {'success': false, 'error': 'Failed to fetch top products'};
      }
    } catch (e) {
      print('🚨 Network error while fetching top products: $e');
      return {'success': false, 'error': 'Network error: $e'};
    }
  }
}
