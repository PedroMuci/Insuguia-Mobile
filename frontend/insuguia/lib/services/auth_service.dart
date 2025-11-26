import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  AuthService._internal();
  static final AuthService instance = AuthService._internal();

  static const String baseUrl = 'http://127.0.0.1:8000/api';

  String? _token;
  Map<String, dynamic>? _user;
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs?.getString('auth_token');

    final userJson = _prefs?.getString('user_json');
    if (userJson != null) {
      _user = jsonDecode(userJson) as Map<String, dynamic>;
    }
  }

  bool get isLoggedIn => _token != null;
  Map<String, dynamic>? get user => _user;
  String? get token => _token;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      _token = body['access_token'];
      _user = Map<String, dynamic>.from(body['user']);

      await _prefs?.setString('auth_token', _token!);
      await _prefs?.setString('user_json', jsonEncode(_user));

      notifyListeners(); 

      return {'success': true};
    }

    return {
      'success': false,
      'message': 'Credenciais inválidas',
      'statusCode': res.statusCode,
    };
  }

  Future<Map<String, dynamic>> registerAsPatient({
    required String nome,
    required String email,
    required String password,
    required String sexo,
    required int idade,
  }) async {
    final url = Uri.parse('$baseUrl/register');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'email': email,
        'password': password,
        'sexo': sexo,
        'idade': idade,
      }),
    );

    if (res.statusCode == 201) {
      return {'success': true};
    }

    return {'success': false, 'message': 'Erro ao registrar'};
  }

  Future<void> logout() async {
    if (_token != null) {
      final url = Uri.parse('$baseUrl/logout');
      try {
        await http.post(url, headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        });
      } catch (_) {}
    }

    _token = null;
    _user = null;
    await _prefs?.remove('auth_token');
    await _prefs?.remove('user_json');

    notifyListeners(); 
  }

  Future<bool> refreshUser() async {
    if (_token == null) return false;

    final url = Uri.parse('$baseUrl/user');
    final res = await http.get(url, headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $_token',
    });

    if (res.statusCode == 200) {
      _user = jsonDecode(res.body);
      await _prefs?.setString('user_json', jsonEncode(_user));

      notifyListeners();
      return true;
    }

    return false;
  }

  Future<bool> requireLogin(BuildContext context) async {
    if (!isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/login_required');
      return false;
    }

    final stillValid = await refreshUser();
    if (!stillValid) {
      Navigator.pushReplacementNamed(context, '/login_required');
      return false;
    }

    return true;
  }
}
