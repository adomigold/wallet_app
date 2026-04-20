import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../utils/theme.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  String? _accessToken;

  // Token management

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
  }

  Future<void> _saveTokens(String access, String refresh) async {
    _accessToken = access;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', access);
    await prefs.setString('refresh_token', refresh);
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  bool get isLoggedIn => _accessToken != null;

  Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      };

  // HTTP helpers

  Future<Map<String, dynamic>> _handleResponse(http.Response res) async {
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['message'] ?? 'Something went wrong';
    throw ApiException(msg, statusCode: res.statusCode);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final res =
        await http.get(Uri.parse('$kBaseUrl$path'), headers: _authHeaders);
    return _handleResponse(res);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body,
      {Map<String, String>? extra}) async {
    final headers = {..._authHeaders, ...?extra};
    final res = await http.post(
      Uri.parse('$kBaseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  // Auth

  Future<User> login(String email, String password) async {
    final data =
        await _post('/auth/login', {'email': email, 'password': password});
    await _saveTokens(
        data['data']['accessToken'], data['data']['refreshToken']);
    return User.fromJson(data['data']['user']);
  }

  Future<User> register(String email, String password, String fullName) async {
    final data = await _post('/auth/register', {
      'email': email,
      'password': password,
      'fullName': fullName,
    });
    return User.fromJson(data['data']);
  }

  Future<void> logout() async {
    try {
      await _post('/auth/logout', {});
    } catch (_) {}
    await clearTokens();
  }

  Future<User> getMe() async {
    final data = await _get('/auth/me');
    return User.fromJson(data['data']);
  }

  // Wallet

  Future<Wallet> getBalance() async {
    final data = await _get('/wallet/balance');
    return Wallet.fromJson(data['data']);
  }

  Future<List<Transaction>> getTransactions({int page = 1}) async {
    final data = await _get('/wallet/transactions?page=$page&limit=20');
    final list = data['data'] as List;
    return list.map((e) => Transaction.fromJson(e)).toList();
  }

  Future<void> transfer(String receiverUserId, double amount,
      {String? description}) async {
    await _post('/wallet/transfer', {
      'receiverUserId': receiverUserId,
      'amount': amount,
      'currency': 'TZS',
      if (description != null && description.isNotEmpty)
        'description': description,
    });
  }

  // Topup Requests

  Future<void> requestTopup(double amount, {String? notes}) async {
    await _post('/topup-requests', {
      'amount': amount,
      'currency': 'TZS',
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
  }

  Future<List<TopupRequest>> getMyTopupRequests() async {
    final data = await _get('/topup-requests/my');
    final list = data['data'] as List;
    return list.map((e) => TopupRequest.fromJson(e)).toList();
  }
}
