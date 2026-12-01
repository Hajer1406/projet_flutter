class StudentAttendanceItem {
  final int studentId;
  final String studentName;
  final String studentEmail;
  final String? avatarUrl;
  final int? attendanceId;
  String status; // 'PRESENT', 'ABSENT', 'LATE', 'EXCUSED'
  final String declaredBy;
  final String? selfDeclaredAt;
  String notes;

  StudentAttendanceItem({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    this.avatarUrl,
    this.attendanceId,
    required this.status,
    required this.declaredBy,
    this.selfDeclaredAt,
    this.notes = '',
  });

  factory StudentAttendanceItem.fromJson(Map<String, dynamic> json) {
    return StudentAttendanceItem(
      studentId: json['student_id'] as int,
      studentName: json['student_name'] as String,
      studentEmail: json['student_email'] as String,
      avatarUrl: json['avatar_url'] as String?,
      attendanceId: json['attendance_id'] as int?,
      status: json['status'] as String? ?? 'PRESENT',
      declaredBy: json['declared_by'] as String? ?? 'NONE',
      selfDeclaredAt: json['self_declared_at'] as String?,
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'student_id': studentId,
      'status': status,
      'notes': notes,
    };
  }
}

class AttendanceHistoryItem {
  final int attendanceId;
  final int sessionId;
  final String courseName;
  final String courseCode;
  final String courseColor;
  final String teacherName;
  final String sessionDate;
  final String startTime;
  final String endTime;
  final String room;
  final String status;
  final String declaredBy;
  final bool teacherValidated;
  final String notes;
  final bool hasClaim;
  final int? claimId;
  final String? claimStatus;

  AttendanceHistoryItem({
    required this.attendanceId,
    required this.sessionId,
    required this.courseName,
    required this.courseCode,
    required this.courseColor,
    required this.teacherName,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.status,
    required this.declaredBy,
    required this.teacherValidated,
    required this.notes,
    required this.hasClaim,
    this.claimId,
    this.claimStatus,
  });

  bool get isAbsent => status == 'ABSENT';
  bool get isPresent => status == 'PRESENT';
  bool get isLate => status == 'LATE';
  bool get isExcused => status == 'EXCUSED';

  factory AttendanceHistoryItem.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryItem(
      attendanceId: json['attendance_id'] as int,
      sessionId: json['session_id'] as int,
      courseName: json['course_name'] as String,
      courseCode: json['course_code'] as String,
      courseColor: json['course_color'] as String? ?? '#3B82F6',
      teacherName: json['teacher_name'] as String,
      sessionDate: json['session_date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      room: json['room'] as String,
      status: json['status'] as String,
      declaredBy: json['declared_by'] as String? ?? 'NONE',
      teacherValidated: json['teacher_validated'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
      hasClaim: json['has_claim'] as bool? ?? false,
      claimId: json['claim_id'] as int?,
      claimStatus: json['claim_status'] as String?,
    );
  }
}
