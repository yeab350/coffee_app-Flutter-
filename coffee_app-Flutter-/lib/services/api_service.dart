import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../models/order.dart';
import '../models/cart.dart';
import 'token_storage.dart';

class AccountProfile {
  const AccountProfile({
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String name;
  final String email;
  final String role;
  final int createdAt;

  factory AccountProfile.fromJson(Map<String, dynamic> json) {
    final roleRaw = (json['role'] as String?)?.trim();
    final role = (roleRaw == null || roleRaw.isEmpty)
        ? ((json['isAdmin'] == true) ? 'admin' : 'member')
        : roleRaw.toLowerCase();
    return AccountProfile(
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: role,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdminUserRow {
  const AdminUserRow({
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
    required this.totalSpent,
  });

  final String name;
  final String email;
  final String role;
  final int createdAt;
  final double totalSpent;

  factory AdminUserRow.fromJson(Map<String, dynamic> json) {
    final roleRaw = (json['role'] as String?)?.trim();
    final role = (roleRaw == null || roleRaw.isEmpty)
        ? ((json['isAdmin'] == true) ? 'admin' : 'member')
        : roleRaw.toLowerCase();
    return AdminUserRow(
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: role,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class AdminSummary {
  const AdminSummary({
    required this.primaryAdminEmail,
    required this.totalSignups,
    required this.totalSpent,
    required this.users,
  });

  final String primaryAdminEmail;
  final int totalSignups;
  final double totalSpent;
  final List<AdminUserRow> users;

  factory AdminSummary.fromJson(Map<String, dynamic> json) {
    final list = (json['users'] is List)
        ? (json['users'] as List)
              .whereType<Map<String, dynamic>>()
              .map(AdminUserRow.fromJson)
              .toList(growable: false)
        : const <AdminUserRow>[];
    return AdminSummary(
      primaryAdminEmail: (json['primaryAdminEmail'] as String?) ?? '',
      totalSignups: (json['totalSignups'] as num?)?.toInt() ?? 0,
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0,
      users: list,
    );
  }
}

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

class ApiService {
  ApiService({http.Client? client, TokenStorage? tokenStorage, String? baseUrl})
    : _client = client ?? http.Client(),
      _tokenStorage = tokenStorage ?? SecureTokenStorage(),
      baseUrl =
          (baseUrl ??
                  const String.fromEnvironment(
                    'API_BASE_URL',
                    defaultValue: 'http://127.0.0.1:5175',
                  ))
              .trim(),
      productsPath = const String.fromEnvironment(
        'PRODUCTS_PATH',
        defaultValue: '/products',
      ).trim();

  String? _sessionToken;

  /// Default is `http://127.0.0.1:5175` (best for a real device over USB).
  ///
  /// Real device over USB:
  /// - Run `adb reverse tcp:5175 tcp:5175`
  /// - Use `API_BASE_URL=http://127.0.0.1:5175` (default)
  ///
  /// Android emulator:
  /// - Use `--dart-define=API_BASE_URL=http://10.0.2.2:5175`
  ///
  /// Wi‑Fi device (no USB):
  /// - Use your PC LAN IP like `http://192.168.x.y:5175`
  final String baseUrl;

  /// Configurable products endpoint path.
  /// If your backend does not implement `/products`, pass e.g.
  /// `--dart-define=PRODUCTS_PATH=/items`.
  final String productsPath;

  final http.Client _client;
  final TokenStorage _tokenStorage;

  Future<String?> getToken() async {
    final t = _sessionToken;
    if (t != null && t.isNotEmpty) return t;
    return _tokenStorage.readToken();
  }

  Future<void> saveToken(String token, {required bool persist}) async {
    _sessionToken = token;
    if (persist) {
      await _tokenStorage.writeToken(token);
    } else {
      // Ensure we don't keep a previously remembered token around.
      await _tokenStorage.deleteToken();
    }
  }

  Future<void> clearToken() async {
    _sessionToken = null;
    await _tokenStorage.deleteToken();
  }

  Future<AccountProfile> fetchMe() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw ApiException('You are not logged in.', statusCode: 401);
    }

    http.Response response;
    try {
      response = await _client.get(
        _uri('/auth/me'),
        headers: _jsonHeaders(token: token),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      await clearToken();
      throw ApiException(
        'Session expired. Please log in again.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    final userJson =
        decoded is Map<String, dynamic> &&
            decoded['user'] is Map<String, dynamic>
        ? (decoded['user'] as Map<String, dynamic>)
        : const <String, dynamic>{};
    return AccountProfile.fromJson(userJson);
  }

  Uri _uri(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalized');
  }

  Map<String, String> _jsonHeaders({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } catch (_) {
      // ignore
    }
    return 'Request failed (${response.statusCode})';
  }

  /// Logs in using your existing backend.
  /// Expects a JSON response that includes a `token` field.
  Future<void> login({
    required String email,
    required String password,
    bool persistToken = true,
  }) async {
    http.Response response;
    try {
      response = await _client.post(
        _uri('/auth/login'),
        headers: _jsonHeaders(),
        body: jsonEncode({'email': email, 'password': password}),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. '
        'On a real phone, 10.0.2.2 only works on the emulator. '
        'Use adb reverse or your PC LAN IP.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. '
        'Check the server is running and reachable from this device.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['token'] is! String) {
      throw ApiException('Login response did not include a token.');
    }

    await saveToken(decoded['token'] as String, persist: persistToken);
  }

  /// Fetches products from your existing backend.
  /// Default endpoint is `/products`. If your backend uses a different path,
  /// update this method to match (do not change backend logic).
  Future<List<Product>> fetchProducts() async {
    final token = await getToken();

    http.Response response;
    try {
      response = await _client.get(
        _uri(productsPath),
        headers: _jsonHeaders(token: token),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. '
        'Check the server is running and reachable from this device.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. '
        'Check the server is running and reachable from this device.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      await clearToken();
      throw ApiException(
        'Session expired. Please log in again.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 404) {
        throw ApiException(
          'Products endpoint not found (404): ${_uri(productsPath)}. '
          'Your backend must provide a products listing route, or set PRODUCTS_PATH to the correct one.',
          statusCode: response.statusCode,
        );
      }
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);

    // Support common shapes:
    // - [ {..}, {..} ]
    // - { "products": [ {..} ] }
    final List<dynamic> list = switch (decoded) {
      List<dynamic> value => value,
      Map<String, dynamic> map when map['products'] is List<dynamic> =>
        map['products'] as List<dynamic>,
      _ => const <dynamic>[],
    };

    return list
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList(growable: false);
  }

  Future<List<Order>> fetchMyOrders() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw ApiException('You are not logged in.', statusCode: 401);
    }

    http.Response response;
    try {
      response = await _client.get(
        _uri('/orders/my'),
        headers: _jsonHeaders(token: token),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. '
        'Check the server is running and reachable from this device.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. '
        'Check the server is running and reachable from this device.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      await clearToken();
      throw ApiException(
        'Session expired. Please log in again.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list =
        decoded is Map<String, dynamic> && decoded['orders'] is List<dynamic>
        ? decoded['orders'] as List<dynamic>
        : const <dynamic>[];

    return list
        .whereType<Map<String, dynamic>>()
        .map(Order.fromJson)
        .toList(growable: false);
  }

  Future<List<Order>> checkoutCart(List<CartItem> items) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw ApiException('You are not logged in.', statusCode: 401);
    }
    if (items.isEmpty) {
      throw ApiException('Cart is empty', statusCode: 400);
    }

    http.Response response;
    try {
      response = await _client.post(
        _uri('/orders/checkout'),
        headers: _jsonHeaders(token: token),
        body: jsonEncode({'cartItems': items.map((i) => i.toJson()).toList()}),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      await clearToken();
      throw ApiException(
        'Session expired. Please log in again.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> list =
        decoded is Map<String, dynamic> && decoded['orders'] is List<dynamic>
        ? decoded['orders'] as List<dynamic>
        : const <dynamic>[];

    return list
        .whereType<Map<String, dynamic>>()
        .map(Order.fromJson)
        .toList(growable: false);
  }

  Future<AdminSummary> fetchAdminSummary() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw ApiException('You are not logged in.', statusCode: 401);
    }

    http.Response response;
    try {
      response = await _client.get(
        _uri('/admin/users'),
        headers: _jsonHeaders(token: token),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      if (response.statusCode == 401) {
        await clearToken();
      }
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw ApiException('Invalid admin response');
    }
    return AdminSummary.fromJson(decoded);
  }

  Future<void> promoteToAdmin(String email) async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw ApiException('You are not logged in.', statusCode: 401);
    }

    http.Response response;
    try {
      response = await _client.post(
        _uri('/admin/promote'),
        headers: _jsonHeaders(token: token),
        body: jsonEncode({'email': email}),
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot reach the API at $baseUrl. Check the server is running.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      if (response.statusCode == 401) {
        await clearToken();
      }
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }
  }
}
