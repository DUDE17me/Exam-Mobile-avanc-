class Subject {
  final int id;
  final String name;
  final int credits;
  final String? description;
  final int? teacherId;
  final String? teacherName;

  Subject({
    required this.id,
    required this.name,
    required this.credits,
    this.description,
    this.teacherId,
    this.teacherName,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    String? tName;
    if (json['teacher'] != null) {
      tName = '${json['teacher']['firstName']} ${json['teacher']['lastName']}';
    }
    return Subject(
      id: json['id'],
      name: json['name'],
      credits: json['credits'],
      description: json['description'],
      teacherId: json['teacherId'],
      teacherName: tName,
    );
  }
}
