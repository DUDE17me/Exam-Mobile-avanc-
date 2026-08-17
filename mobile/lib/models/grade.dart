import 'subject.dart';

class Grade {
  final int id;
  final double value;
  final String type;
  final DateTime date;
  final bool isValidated;
  final Subject? subject;
  final Map<String, dynamic>? student;

  Grade({
    required this.id,
    required this.value,
    required this.type,
    required this.date,
    required this.isValidated,
    this.subject,
    this.student,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'],
      value: (json['value'] as num).toDouble(),
      type: json['type'],
      date: DateTime.parse(json['date']),
      isValidated: json['isValidated'] ?? false,
      subject: json['subject'] != null ? Subject.fromJson(json['subject']) : null,
      student: json['student'],
    );
  }
}
