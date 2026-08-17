import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api_constants.dart';
import '../models/subject.dart';
import '../models/grade.dart';
import '../models/notification.dart';

class DataProvider with ChangeNotifier {
  String? _token;
  String? _role;

  List<Subject> _subjects = [];
  List<Grade> _grades = [];
  List<NotificationModel> _notifications = [];
  Map<String, dynamic> _results = {
    'globalAverage': 0.0,
    'validatedCredits': 0,
    'totalCredits': 0,
    'academicStatus': 'En attente',
    'subjectsDetails': [],
  };

  // Listes pour les vues Enseignant et Admin
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _teachers = [];
  List<Map<String, dynamic>> _students = [];

  bool _isLoading = false;

  List<Subject> get subjects => _subjects;
  List<Grade> get grades => _grades;
  List<NotificationModel> get notifications => _notifications;
  Map<String, dynamic> get results => _results;
  List<Map<String, dynamic>> get users => _users;
  List<Map<String, dynamic>> get teachers => _teachers;
  List<Map<String, dynamic>> get students => _students;
  bool get isLoading => _isLoading;

  // En-tête d'autorisation
  Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };
  }

  // Mettre à jour les informations d'authentification depuis AuthProvider
  void updateAuth(String? token, String? role) {
    final bool authChanged = _token != token || _role != role;
    _token = token;
    _role = role;
    
    // Si l'auth a changé et qu'on est authentifié, on recharge automatiquement les données
    if (authChanged && token != null) {
      fetchData();
    }
  }

  Future<void> fetchData() async {
    if (_token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final List<Future> futures = [
        _fetchSubjects(),
        _fetchGrades(),
        _fetchNotifications(),
      ];

      if (_role == 'STUDENT') {
        futures.add(_fetchResults());
      } else if (_role == 'TEACHER') {
        futures.add(_fetchStudents());
      } else if (_role == 'ADMIN') {
        futures.add(_fetchUsers());
        futures.add(_fetchTeachers());
        futures.add(_fetchStudents());
      }

      await Future.wait(futures);
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- GETTERS & FETCHES ---

  Future<void> _fetchSubjects() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.subjectsEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      _subjects = data.map((json) => Subject.fromJson(json)).toList();
    }
  }

  Future<void> _fetchGrades() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.gradesEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      _grades = data.map((json) => Grade.fromJson(json)).toList();
    }
  }

  Future<void> _fetchResults() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resultsEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      _results = json.decode(response.body);
    }
  }

  Future<void> _fetchNotifications() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.notificationsEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      _notifications = data.map((json) => NotificationModel.fromJson(json)).toList();
    }
  }

  Future<void> _fetchUsers() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.usersEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      _users = List<Map<String, dynamic>>.from(data);
    }
  }

  Future<void> _fetchTeachers() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.teachersEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      _teachers = List<Map<String, dynamic>>.from(data);
    }
  }

  Future<void> _fetchStudents() async {
    final response = await http.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.studentsEndpoint}'), headers: _headers);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      _students = List<Map<String, dynamic>>.from(data);
    }
  }

  // Filtrer les notes par matière
  List<Grade> getGradesForSubject(int subjectId) {
    return _grades.where((g) => g.subject?.id == subjectId).toList();
  }

  // --- CRUD ET ACTIONS ---

  // 1. GESTION DES UTILISATEURS (ADMIN ONLY)
  Future<bool> createUser({
    required String email,
    required String password,
    required String role,
    required String firstName,
    required String lastName,
    String? className,
    String? level,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.usersEndpoint}'),
        headers: _headers,
        body: json.encode({
          'email': email,
          'password': password,
          'role': role,
          'firstName': firstName,
          'lastName': lastName,
          'className': className,
          'level': level,
        }),
      );

      if (response.statusCode == 201) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateUser(int userId, {
    String? email,
    String? password,
    String? firstName,
    String? lastName,
    String? className,
    String? level,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.usersEndpoint}/$userId'),
        headers: _headers,
        body: json.encode({
          if (email != null) 'email': email,
          if (password != null && password.isNotEmpty) 'password': password,
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
          if (className != null) 'className': className,
          if (level != null) 'level': level,
        }),
      );

      if (response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteUser(int userId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.usersEndpoint}/$userId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 2. GESTION DES MATIÈRES (ADMIN ONLY)
  Future<bool> createSubject({
    required String name,
    required int credits,
    String? description,
    int? teacherId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.subjectsEndpoint}'),
        headers: _headers,
        body: json.encode({
          'name': name,
          'credits': credits,
          'description': description,
          'teacherId': teacherId,
        }),
      );

      if (response.statusCode == 201) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateSubject(int id, {
    String? name,
    int? credits,
    String? description,
    int? teacherId,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.subjectsEndpoint}/$id'),
        headers: _headers,
        body: json.encode({
          if (name != null) 'name': name,
          if (credits != null) 'credits': credits,
          if (description != null) 'description': description,
          'teacherId': teacherId, // On passe directement (peut être null pour désassigner)
        }),
      );

      if (response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSubject(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.subjectsEndpoint}/$id'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 3. GESTION DES NOTES (TEACHER & ADMIN)
  Future<bool> createGrade({
    required double value,
    required String type,
    required int studentId,
    required int subjectId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.gradesEndpoint}'),
        headers: _headers,
        body: json.encode({
          'value': value,
          'type': type,
          'studentId': studentId,
          'subjectId': subjectId,
        }),
      );

      if (response.statusCode == 201) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateGrade(int id, {
    required double value,
    required String type,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.gradesEndpoint}/$id'),
        headers: _headers,
        body: json.encode({
          'value': value,
          'type': type,
        }),
      );

      if (response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> validateGrade(int gradeId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.gradesEndpoint}/$gradeId/validate'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // 4. NOTIFICATIONS (TEACHER & ADMIN)
  Future<bool> sendNotification({
    required String title,
    required String message,
    required int studentId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.notificationsEndpoint}'),
        headers: _headers,
        body: json.encode({
          'title': title,
          'message': message,
          'studentId': studentId,
        }),
      );

      if (response.statusCode == 201) {
        await fetchData();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> markNotificationAsRead(int id) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.notificationsEndpoint}/$id/read'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        // Mettre à jour localement sans re-fetch pour être super réactif
        final int index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          final oldNotif = _notifications[index];
          _notifications[index] = NotificationModel(
            id: oldNotif.id,
            title: oldNotif.title,
            message: oldNotif.message,
            isRead: true,
            date: oldNotif.date,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      print('Erreur marquage notification: $e');
    }
  }

  // Obtenir les résultats détaillés d'un étudiant spécifique (pour Admin/Scolarité)
  Future<Map<String, dynamic>?> getStudentResults(int studentId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resultsEndpoint}?studentId=$studentId'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
