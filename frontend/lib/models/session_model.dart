import 'package:flutter/material.dart';

class SessionModel {
  final int id;
  final int courseId;
  final String courseName;
  final String courseCode;
  final String courseColor;
  final int teacherId;
  final String teacherName;
  final int classGroupId;
  final String className;
  final String room;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String sessionDate;
  final String status; // 'SCHEDULED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED'
  final bool isValidated;
  final String? sessionCode;
  final String? studentAttendanceStatus; // 'PRESENT', 'ABSENT', 'LATE', 'EXCUSED'
  final int presentCount;
  final int totalStudents;

  SessionModel({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.courseCode,
    required this.courseColor,
    required this.teacherId,
    required this.teacherName,
    required this.classGroupId,
    required this.className,
    required this.room,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.sessionDate,
    required this.status,
    required this.isValidated,
    this.sessionCode,
    this.studentAttendanceStatus,
    this.presentCount = 0,
    this.totalStudents = 0,
  });

  Color get color {
    try {
      final hex = courseColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF3B82F6);
    }
  }

  String get dayName {
    switch (dayOfWeek) {
      case 1:
        return 'Lundi';
      case 2:
        return 'Mardi';
      case 3:
        return 'Mercredi';
      case 4:
        return 'Jeudi';
      case 5:
        return 'Vendredi';
      case 6:
        return 'Samedi';
      case 7:
        return 'Dimanche';
      default:
        return '';
    }
  }

  String get timeRange => '$startTime - $endTime';

  bool get isCompleted => status == 'COMPLETED';
  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isScheduled => status == 'SCHEDULED';
  bool get isClosed => isValidated || isCompleted;

  // ─── Fenêtre temporelle d'émargement ──────────────────────────────────────
  // Paramètres configurables (correspondant à institution_settings de Supabase) :
  static const int _minutesBeforeCheckin = 15;  // Fenêtre pré-séance (absence préventive)
  static const int _minutesAfterStart   = 30;   // Durée après le début pour pointer présent

  /// DateTime de début réel de la séance (date + heure)
  DateTime get _sessionStart {
    final parts = startTime.split(':');
    final d = DateTime.tryParse(sessionDate) ?? DateTime.now();
    return DateTime(d.year, d.month, d.day,
        int.tryParse(parts[0]) ?? 8, int.tryParse(parts[1]) ?? 0);
  }

  /// Fenêtre pré-séance : étudiant peut déclarer son absence préventive
  /// (de [start - 15 min] jusqu'au début de la séance)
  bool get isInAbsenceDeclarationWindow {
    if (isClosed || isInProgress) return false;
    final now = DateTime.now();
    final windowStart = _sessionStart.subtract(
        const Duration(minutes: _minutesBeforeCheckin));
    return now.isAfter(windowStart) && now.isBefore(_sessionStart);
  }

  /// Fenêtre de présence : étudiant peut s'émarger présent
  /// (Dès que la séance est EN COURS ou dans la fenêtre temporelle autorisée)
  bool get isInPresenceCheckinWindow {
    if (isClosed) return false;
    if (isInProgress) return true;
    final now = DateTime.now();
    final checkinDeadline = _sessionStart.add(
        const Duration(minutes: _minutesAfterStart));
    return now.isAfter(_sessionStart) && now.isBefore(checkinDeadline);
  }

  /// Vrai si l'une ou l'autre des fenêtres est ouverte
  bool get isCheckinWindowOpen =>
      isInProgress || isInAbsenceDeclarationWindow || isInPresenceCheckinWindow;

  /// Message d'explication du statut de la fenêtre
  String get checkinWindowInfo {
    if (isClosed) { return 'Appel clôturé par l\'enseignant'; }
    if (isInProgress) { return 'Séance en cours • Émargement ouvert'; }
    final now = DateTime.now();
    final windowStart = _sessionStart.subtract(
        const Duration(minutes: _minutesBeforeCheckin));
    final checkinDeadline = _sessionStart.add(
        const Duration(minutes: _minutesAfterStart));
    if (now.isBefore(windowStart)) {
      final diff = windowStart.difference(now);
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      return h > 0
          ? 'Ouverture dans ${h}h${m.toString().padLeft(2, '0')}min'
          : 'Ouverture dans ${m}min';
    }
    if (now.isAfter(checkinDeadline)) {
      return 'Fenêtre d\'émargement expirée';
    }
    return 'Fenêtre ouverte';
  }

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'] as int,
      courseId: json['course_id'] as int,
      courseName: json['course_name'] as String,
      courseCode: json['course_code'] as String,
      courseColor: json['course_color'] as String? ?? '#3B82F6',
      teacherId: json['teacher_id'] as int,
      teacherName: json['teacher_name'] as String,
      classGroupId: json['class_group_id'] as int,
      className: json['class_name'] as String,
      room: json['room'] as String,
      dayOfWeek: json['day_of_week'] as int,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      sessionDate: json['session_date'] as String,
      status: json['status'] as String,
      isValidated: json['is_validated'] as bool? ?? false,
      sessionCode: json['session_code'] as String?,
      studentAttendanceStatus: json['student_attendance_status'] as String?,
      presentCount: json['present_count'] as int? ?? 0,
      totalStudents: json['total_students'] as int? ?? 0,
    );
  }
}
