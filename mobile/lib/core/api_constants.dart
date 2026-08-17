import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) {
      // Sur le web, le navigateur accède directement à localhost
      return 'http://localhost:3000/api';
    } else {
      // Sur l'émulateur Android, localhost pointe vers l'émulateur lui-même,
      // donc on utilise 10.0.2.2 pour pointer vers la machine hôte.
      return 'http://10.0.2.2:3000/api';
    }
  }
  
  static const String subjectsEndpoint = '/subjects';
  static const String gradesEndpoint = '/grades';
  static const String resultsEndpoint = '/results';
  static const String notificationsEndpoint = '/notifications';
  static const String loginEndpoint = '/auth/login';
  static const String profileEndpoint = '/profile';
  static const String usersEndpoint = '/users';
  static const String teachersEndpoint = '/teachers';
  static const String studentsEndpoint = '/students';
}
