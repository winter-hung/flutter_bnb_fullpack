import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../app_config.dart'; // 取 apiBase

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? get token => _token;

  Future<bool> devOneTap({String username = 'demo', String email = 'demo@example.com'}) async {
    final uri = Uri.parse('$apiBase/auth/dev_one_tap');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'email': email}),
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      _token = data['access_token'] as String?;
      notifyListeners();
      return _token != null;
    }
    return false;
  }

  Future<bool> login({String? username, String? email, required String password}) async {
    final uri = Uri.parse('$apiBase/auth/login');
    final body = <String, dynamic>{'password': password};
    if (username != null) body['username'] = username;
    if (email != null) body['email'] = email;

    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      _token = data['access_token'] as String?;
      notifyListeners();
      return _token != null;
    }
    return false;
  }

  Future<bool> register({required String username, required String email, required String password}) async {
    final uri = Uri.parse('$apiBase/auth/register');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'email': email, 'password': password}),
    );
    return resp.statusCode == 201;
  }

  Future<Map<String, dynamic>?> profile() async {
    if (_token == null) return null;
    final uri = Uri.parse('$apiBase/auth/profile');
    final resp = await http.get(uri, headers: {'Authorization': 'Bearer $_token'});
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    }
    return null;
  }

  void setToken(String? t) {
    _token = t;
    notifyListeners();
  }

  void logout() {
    _token = null;
    notifyListeners();
  }
}
