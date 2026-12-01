import 'package:flutter/material.dart';

class ClaimModel {
  final int id;
  final int attendanceId;
  final int studentId;
  final String studentName;
  final String studentEmail;
  final String? avatarUrl;
  final String className;
  final int sessionId;
  final String courseName;
  final String courseColor;
  final String sessionDate;
  final String sessionTime;
  final String reason;
  final String? proofDocumentUrl;
  final String status; // 'PENDING_TEACHER', 'PENDING_DIRECTOR', 'APPROVED', 'REJECTED'
  final String? teacherComment;
  final String? teacherDecisionAt;
  final String? directorComment;
  final String? directorDecisionAt;
  final String createdAt;

  ClaimModel({
    required this.id,
    required this.attendanceId,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    this.avatarUrl,
    required this.className,
    required this.sessionId,
    required this.courseName,
    required this.courseColor,
    required this.sessionDate,
    required this.sessionTime,
    required this.reason,
    this.proofDocumentUrl,
    required this.status,
    this.teacherComment,
    this.teacherDecisionAt,
    this.directorComment,
    this.directorDecisionAt,
    required this.createdAt,
  });

  bool get isPendingTeacher => status == 'PENDING_TEACHER';
  bool get isPendingDirector => status == 'PENDING_DIRECTOR';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';

  String get statusLabel {
    switch (status) {
      case 'PENDING_TEACHER':
        return 'En attente Enseignant';
      case 'PENDING_DIRECTOR':
        return 'En arbitrage Direction';
      case 'APPROVED':
        return 'Acceptée / Justifiée';
      case 'REJECTED':
        return 'Rejetée';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'PENDING_TEACHER':
        return const Color(0xFFF59E0B); // Amber
      case 'PENDING_DIRECTOR':
        return const Color(0xFF8B5CF6); // Purple
      case 'APPROVED':
        return const Color(0xFF10B981); // Emerald
      case 'REJECTED':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF64748B);
    }
  }

  factory ClaimModel.fromJson(Map<String, dynamic> json) {
    return ClaimModel(
      id: json['id'] as int,
      attendanceId: json['attendance_id'] as int,
      studentId: json['student_id'] as int,
      studentName: json['student_name'] as String,
      studentEmail: json['student_email'] as String,
      avatarUrl: json['avatar_url'] as String?,
      className: json['class_name'] as String? ?? 'Classe',
      sessionId: json['session_id'] as int,
      courseName: json['course_name'] as String,
      courseColor: json['course_color'] as String? ?? '#3B82F6',
      sessionDate: json['session_date'] as String,
      sessionTime: json['session_time'] as String,
      reason: json['reason'] as String,
      proofDocumentUrl: json['proof_document_url'] as String?,
      status: json['status'] as String,
      teacherComment: json['teacher_comment'] as String?,
      teacherDecisionAt: json['teacher_decision_at'] as String?,
      directorComment: json['director_comment'] as String?,
      directorDecisionAt: json['director_decision_at'] as String?,
      createdAt: json['created_at'] as String,
    );
  }
}
