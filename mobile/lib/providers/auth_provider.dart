import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_constants.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _role;
  String? _email;
  String? _firstName;
  String? _lastName;
  int? _studentId;
  int? _teacherId;
  int? _userId;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isAuthenticated => _token != null;
  String? get token => _token;
  String? get role => _role;
  String? get email => _email;
  String? get firstName => _firstName;
  String? get lastName => _lastName;
  int? get studentId => _studentId;
  int? get teacherId => _teacherId;
  int? get userId => _userId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // En-tête HTTP pour les requêtes authentifiées
  Map<String, String> get authHeaders {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        _token = responseData['token'];
        final userJson = responseData['user'];
        _role = userJson['role'];
        _email = userJson['email'];
        _firstName = userJson['firstName'];
        _lastName = userJson['lastName'];
        _studentId = userJson['studentId'];
        _teacherId = userJson['teacherId'];
        _userId = userJson['id'];

        // Sauvegarder dans SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final userData = json.encode({
          'token': _token,
          'role': _role,
          'email': _email,
          'firstName': _firstName,
          'lastName': _lastName,
          'studentId': _studentId,
          'teacherId': _teacherId,
          'userId': _userId,
        });
        await prefs.setString('user_session', userData);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = responseData['error'] ?? 'Une erreur est survenue lors de la connexion';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Impossible de se connecter au serveur : $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _email = null;
    _firstName = null;
    _lastName = null;
    _studentId = null;
    _teacherId = null;
    _userId = null;
    _errorMessage = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_session');
    notifyListeners();
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('user_session')) {
      return false;
    }

    try {
      final userDataStr = prefs.getString('user_session');
      if (userDataStr == null) return false;

      final userData = json.decode(userDataStr) as Map<String, dynamic>;
      _token = userData['token'];
      _role = userData['role'];
      _email = userData['email'];
      _firstName = userData['firstName'];
      _lastName = userData['lastName'];
      _studentId = userData['studentId'];
      _teacherId = userData['teacherId'];
      _userId = userData['userId'];

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
