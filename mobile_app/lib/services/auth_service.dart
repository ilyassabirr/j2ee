import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';

class AuthService extends ChangeNotifier {
  final String baseUrl = '${Config.baseUrl}/auth';
  final Dio _dio = Dio();

  String? _token;
  String? _username;

  String? get token => _token;
  String? get username => _username;
  bool get isAuthenticated => _token != null;

  AuthService() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    _username = prefs.getString('auth_user');
    notifyListeners();
  }

  Future<void> register(String username, String email, String password) async {
    try {
      final response = await _dio.post('$baseUrl/register', data: {
        'username': username,
        'email': email,
        'password': password,
      });
      
      if (response.statusCode == 200) {
        final token = response.data['token'];
        await _saveToken(token);
        await _saveUser(username);
      }
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response?.data ?? 'Registration failed'); 
      } else {
        throw Exception('Connection error: ${e.message}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String username, String password) async {
    try {
      final response = await _dio.post('$baseUrl/authenticate', data: {
        'username': username,
        'password': password,
      });

      if (response.statusCode == 200) {
        final token = response.data['token'];
        await _saveToken(token);
        await _saveUser(username);
      }
    } on DioException catch (e) {
      if (e.response != null) {
         throw Exception(e.response?.data ?? 'Login failed');
      } else {
         throw Exception('Connection error: ${e.message}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    _token = token;
    notifyListeners();
  }

  Future<void> _saveUser(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_user', username);
    _username = username;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
    _token = null;
    _username = null;
    notifyListeners();
  }
}
