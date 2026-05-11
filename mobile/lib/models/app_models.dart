enum UserRole {
  student,
  teacher,
  admin,
  superAdmin;

  static UserRole fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'STUDENT':
        return UserRole.student;
      case 'TEACHER':
        return UserRole.teacher;
      case 'ADMIN':
        return UserRole.admin;
      case 'SUPER_ADMIN':
        return UserRole.superAdmin;
      default:
        return UserRole.student;
    }
  }

  String get label {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.teacher:
        return 'Teacher';
      case UserRole.admin:
        return 'Admin';
      case UserRole.superAdmin:
        return 'Super Admin';
    }
  }

  String get apiValue {
    switch (this) {
      case UserRole.student:
        return 'STUDENT';
      case UserRole.teacher:
        return 'TEACHER';
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.superAdmin:
        return 'SUPER_ADMIN';
    }
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.enabled,
    this.schoolClassDisplayName,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: _readInt(json['id']),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: UserRole.fromApi(json['role'] as String? ?? 'STUDENT'),
      enabled: json['enabled'] as bool? ?? true,
      schoolClassDisplayName: _readNullableString(json['schoolClassDisplayName']),
    );
  }

  final int id;
  final String name;
  final String email;
  final UserRole role;
  final bool enabled;
  final String? schoolClassDisplayName;
}

class GradeEntry {
  const GradeEntry({
    required this.id,
    required this.value,
    required this.title,
    this.comment,
    required this.createdAt,
  });

  factory GradeEntry.fromJson(Map<String, dynamic> json) {
    return GradeEntry(
      id: _readInt(json['id']),
      value: _readInt(json['value']),
      title: json['title'] as String? ?? '',
      comment: _readNullableString(json['comment']),
      createdAt: _readDateTime(json['createdAt']),
    );
  }

  final int id;
  final int value;
  final String title;
  final String? comment;
  final DateTime createdAt;
}

class StudentSubject {
  const StudentSubject({
    required this.classSubjectId,
    required this.subjectName,
    required this.teacherName,
    required this.schoolYear,
    required this.description,
    required this.requiredBook,
    required this.lessonsDescription,
    required this.averageGrade,
    required this.grades,
    this.finalGrade,
    this.finalGradeComment,
  });

  factory StudentSubject.fromJson(Map<String, dynamic> json) {
    final rawGrades = json['grades'] as List<dynamic>? ?? const [];
    return StudentSubject(
      classSubjectId: _readInt(json['classSubjectId']),
      subjectName: json['subjectName'] as String? ?? '',
      teacherName: json['teacherName'] as String? ?? '',
      schoolYear: json['schoolYear'] as String? ?? '',
      description: json['description'] as String? ?? '',
      requiredBook: json['requiredBook'] as String? ?? '',
      lessonsDescription: json['lessonsDescription'] as String? ?? '',
      averageGrade: _readNullableDouble(json['averageGrade']),
      grades: rawGrades
          .map(
            (item) => GradeEntry.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      finalGrade: _readNullableInt(json['finalGrade']),
      finalGradeComment: _readNullableString(json['finalGradeComment']),
    );
  }

  final int classSubjectId;
  final String subjectName;
  final String teacherName;
  final String schoolYear;
  final String description;
  final String requiredBook;
  final String lessonsDescription;
  final double? averageGrade;
  final List<GradeEntry> grades;
  final int? finalGrade;
  final String? finalGradeComment;
}

class StudentDashboard {
  const StudentDashboard({
    required this.user,
    required this.schoolClassDisplayName,
    required this.schoolYear,
    required this.subjects,
  });

  factory StudentDashboard.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['subjects'] as List<dynamic>? ?? const [];
    return StudentDashboard(
      user: AppUser.fromJson(_readMap(json['user'])),
      schoolClassDisplayName: json['schoolClassDisplayName'] as String? ?? '',
      schoolYear: json['schoolYear'] as String? ?? '',
      subjects: rawSubjects
          .map(
            (item) => StudentSubject.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }

  final AppUser user;
  final String schoolClassDisplayName;
  final String schoolYear;
  final List<StudentSubject> subjects;
}

class TeacherAssignmentSummary {
  const TeacherAssignmentSummary({
    required this.classSubjectId,
    required this.schoolClassDisplayName,
    required this.subjectName,
    required this.schoolYear,
    required this.studentCount,
  });

  factory TeacherAssignmentSummary.fromJson(Map<String, dynamic> json) {
    return TeacherAssignmentSummary(
      classSubjectId: _readInt(json['classSubjectId']),
      schoolClassDisplayName: json['schoolClassDisplayName'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      schoolYear: json['schoolYear'] as String? ?? '',
      studentCount: _readInt(json['studentCount']),
    );
  }

  final int classSubjectId;
  final String schoolClassDisplayName;
  final String subjectName;
  final String schoolYear;
  final int studentCount;
}

class TeacherStudent {
  const TeacherStudent({
    required this.studentId,
    required this.studentName,
    required this.averageGrade,
    required this.grades,
    this.finalGrade,
    this.finalGradeComment,
  });

  factory TeacherStudent.fromJson(Map<String, dynamic> json) {
    final rawGrades = json['grades'] as List<dynamic>? ?? const [];
    return TeacherStudent(
      studentId: _readInt(json['studentId']),
      studentName: json['studentName'] as String? ?? '',
      averageGrade: _readNullableDouble(json['averageGrade']),
      grades: rawGrades
          .map(
            (item) => GradeEntry.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      finalGrade: _readNullableInt(json['finalGrade']),
      finalGradeComment: _readNullableString(json['finalGradeComment']),
    );
  }

  final int studentId;
  final String studentName;
  final double? averageGrade;
  final List<GradeEntry> grades;
  final int? finalGrade;
  final String? finalGradeComment;
}

class TeacherAssignmentDetail {
  const TeacherAssignmentDetail({
    required this.classSubjectId,
    required this.schoolClassDisplayName,
    required this.subjectName,
    required this.schoolYear,
    required this.description,
    required this.requiredBook,
    required this.lessonsDescription,
    required this.students,
  });

  factory TeacherAssignmentDetail.fromJson(Map<String, dynamic> json) {
    final rawStudents = json['students'] as List<dynamic>? ?? const [];
    return TeacherAssignmentDetail(
      classSubjectId: _readInt(json['classSubjectId']),
      schoolClassDisplayName: json['schoolClassDisplayName'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      schoolYear: json['schoolYear'] as String? ?? '',
      description: json['description'] as String? ?? '',
      requiredBook: json['requiredBook'] as String? ?? '',
      lessonsDescription: json['lessonsDescription'] as String? ?? '',
      students: rawStudents
          .map(
            (item) => TeacherStudent.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }

  final int classSubjectId;
  final String schoolClassDisplayName;
  final String subjectName;
  final String schoolYear;
  final String description;
  final String requiredBook;
  final String lessonsDescription;
  final List<TeacherStudent> students;
}

class SchoolClassItem {
  const SchoolClassItem({
    required this.id,
    required this.startYear,
    required this.classCode,
    required this.displayName,
    required this.studentCount,
  });

  factory SchoolClassItem.fromJson(Map<String, dynamic> json) {
    return SchoolClassItem(
      id: _readInt(json['id']),
      startYear: _readInt(json['startYear']),
      classCode: json['classCode'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      studentCount: _readInt(json['studentCount']),
    );
  }

  final int id;
  final int startYear;
  final String classCode;
  final String displayName;
  final int studentCount;
}

class SubjectItem {
  const SubjectItem({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredBook,
    required this.lessonsDescription,
  });

  factory SubjectItem.fromJson(Map<String, dynamic> json) {
    return SubjectItem(
      id: _readInt(json['id']),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      requiredBook: json['requiredBook'] as String? ?? '',
      lessonsDescription: json['lessonsDescription'] as String? ?? '',
    );
  }

  final int id;
  final String name;
  final String description;
  final String requiredBook;
  final String lessonsDescription;
}

class ClassSubjectItem {
  const ClassSubjectItem({
    required this.id,
    required this.schoolClassId,
    required this.schoolClassDisplayName,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.schoolYear,
  });

  factory ClassSubjectItem.fromJson(Map<String, dynamic> json) {
    return ClassSubjectItem(
      id: _readInt(json['id']),
      schoolClassId: _readInt(json['schoolClassId']),
      schoolClassDisplayName: json['schoolClassDisplayName'] as String? ?? '',
      subjectId: _readInt(json['subjectId']),
      subjectName: json['subjectName'] as String? ?? '',
      teacherId: _readInt(json['teacherId']),
      teacherName: json['teacherName'] as String? ?? '',
      schoolYear: json['schoolYear'] as String? ?? '',
    );
  }

  final int id;
  final int schoolClassId;
  final String schoolClassDisplayName;
  final int subjectId;
  final String subjectName;
  final int teacherId;
  final String teacherName;
  final String schoolYear;
}

class AdminOverview {
  const AdminOverview({
    required this.totalUsers,
    required this.students,
    required this.teachers,
    required this.classes,
    required this.subjects,
    required this.classSubjects,
    required this.grades,
    required this.finalGrades,
  });

  factory AdminOverview.fromJson(Map<String, dynamic> json) {
    return AdminOverview(
      totalUsers: _readInt(json['totalUsers']),
      students: _readInt(json['students']),
      teachers: _readInt(json['teachers']),
      classes: _readInt(json['classes']),
      subjects: _readInt(json['subjects']),
      classSubjects: _readInt(json['classSubjects']),
      grades: _readInt(json['grades']),
      finalGrades: _readInt(json['finalGrades']),
    );
  }

  final int totalUsers;
  final int students;
  final int teachers;
  final int classes;
  final int subjects;
  final int classSubjects;
  final int grades;
  final int finalGrades;
}

class AdminDashboard {
  const AdminDashboard({
    required this.overview,
    required this.students,
    required this.teachers,
    required this.classes,
    required this.subjects,
    required this.classSubjects,
  });

  factory AdminDashboard.fromJson(Map<String, dynamic> json) {
    final rawStudents = json['students'] as List<dynamic>? ?? const [];
    final rawTeachers = json['teachers'] as List<dynamic>? ?? const [];
    final rawClasses = json['classes'] as List<dynamic>? ?? const [];
    final rawSubjects = json['subjects'] as List<dynamic>? ?? const [];
    final rawClassSubjects = json['classSubjects'] as List<dynamic>? ?? const [];
    return AdminDashboard(
      overview: AdminOverview.fromJson(_readMap(json['overview'])),
      students: rawStudents
          .map((item) => AppUser.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      teachers: rawTeachers
          .map((item) => AppUser.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      classes: rawClasses
          .map(
            (item) => SchoolClassItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      subjects: rawSubjects
          .map(
            (item) => SubjectItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      classSubjects: rawClassSubjects
          .map(
            (item) => ClassSubjectItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }

  final AdminOverview overview;
  final List<AppUser> students;
  final List<AppUser> teachers;
  final List<SchoolClassItem> classes;
  final List<SubjectItem> subjects;
  final List<ClassSubjectItem> classSubjects;
}

class SuperAdminDashboard {
  const SuperAdminDashboard({
    required this.admins,
    required this.superAdmins,
  });

  factory SuperAdminDashboard.fromJson(Map<String, dynamic> json) {
    final rawAdmins = json['admins'] as List<dynamic>? ?? const [];
    final rawSuperAdmins = json['superAdmins'] as List<dynamic>? ?? const [];
    return SuperAdminDashboard(
      admins: rawAdmins
          .map((item) => AppUser.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      superAdmins: rawSuperAdmins
          .map((item) => AppUser.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  final List<AppUser> admins;
  final List<AppUser> superAdmins;
}

Map<String, dynamic> _readMap(Object? value) {
  return Map<String, dynamic>.from(value as Map? ?? const <String, dynamic>{});
}

int _readInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

int? _readNullableInt(Object? value) {
  if (value == null) {
    return null;
  }
  return _readInt(value);
}

double? _readNullableDouble(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value.toString());
}

String? _readNullableString(Object? value) {
  final text = value?.toString();
  if (text == null || text.isEmpty) {
    return null;
  }
  return text;
}

DateTime _readDateTime(Object? value) {
  return DateTime.tryParse(value?.toString() ?? '')?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0);
}
