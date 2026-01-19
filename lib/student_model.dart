class Student {
  final String id;
  final String name;
  final String academicYear;
  final List<SubjectScore> subjects;

  Student({
    required this.id,
    required this.name,
    required this.academicYear,
    required this.subjects,
  });

  Map<String, dynamic> toMap() {
    return {
      'student_id': id,
      'student_name': name,
      'academic_year': academicYear,
      'subjects': subjects.map((s) => s.toMap()).toList(),
    };
  }

  static Student fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['student_id'],
      name: map['student_name'],
      academicYear: map['academic_year'],
      subjects: (map['subjects'] as List)
          .map((s) => SubjectScore.fromMap(s))
          .toList(),
    );
  }
}

class SubjectScore {
  final String subjectName;
  final int score;

  SubjectScore({
    required this.subjectName,
    required this.score,
  });

  Map<String, dynamic> toMap() {
    return {
      'subject_name': subjectName,
      'score': score,
    };
  }

  static SubjectScore fromMap(Map<String, dynamic> map) {
    return SubjectScore(
      subjectName: map['subject_name'],
      score: map['score'],
    );
  }
}
