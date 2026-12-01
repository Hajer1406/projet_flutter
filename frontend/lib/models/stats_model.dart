class StudentStatsModel {
  final int totalSessions;
  final int presentCount;
  final int absentUnexcused;
  final int absentExcused;
  final int lateCount;
  final double attendanceRate;
  final bool disqualificationRisk;
  final int remainingAbsencesBeforeElimination;

  StudentStatsModel({
    required this.totalSessions,
    required this.presentCount,
    required this.absentUnexcused,
    required this.absentExcused,
    required this.lateCount,
    required this.attendanceRate,
    required this.disqualificationRisk,
    required this.remainingAbsencesBeforeElimination,
  });

  factory StudentStatsModel.fromJson(Map<String, dynamic> json) {
    return StudentStatsModel(
      totalSessions: json['total_sessions'] as int? ?? 0,
      presentCount: json['present_count'] as int? ?? 0,
      absentUnexcused: json['absent_unexcused'] as int? ?? 0,
      absentExcused: json['absent_excused'] as int? ?? 0,
      lateCount: json['late_count'] as int? ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 100.0,
      disqualificationRisk: json['disqualification_risk'] as bool? ?? false,
      remainingAbsencesBeforeElimination: json['remaining_absences_before_elimination'] as int? ?? 5,
    );
  }
}

class DirectorStatsModel {
  final double globalAttendanceRate;
  final int totalStudents;
  final int totalTeachers;
  final int totalSessionsThisWeek;
  final int pendingClaimsCount;
  final int claimsPendingDirector;
  final List<Map<String, dynamic>> atRiskStudents;
  final List<Map<String, dynamic>> classStats;
  final List<Map<String, dynamic>> recentActivity;

  DirectorStatsModel({
    required this.globalAttendanceRate,
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalSessionsThisWeek,
    required this.pendingClaimsCount,
    required this.claimsPendingDirector,
    required this.atRiskStudents,
    required this.classStats,
    required this.recentActivity,
  });

  factory DirectorStatsModel.fromJson(Map<String, dynamic> json) {
    return DirectorStatsModel(
      globalAttendanceRate: (json['global_attendance_rate'] as num?)?.toDouble() ?? 0.0,
      totalStudents: json['total_students'] as int? ?? 0,
      totalTeachers: json['total_teachers'] as int? ?? 0,
      totalSessionsThisWeek: json['total_sessions_this_week'] as int? ?? 0,
      pendingClaimsCount: json['pending_claims_count'] as int? ?? 0,
      claimsPendingDirector: json['claims_pending_director'] as int? ?? 0,
      atRiskStudents: List<Map<String, dynamic>>.from(json['at_risk_students'] ?? []),
      classStats: List<Map<String, dynamic>>.from(json['class_stats'] ?? []),
      recentActivity: List<Map<String, dynamic>>.from(json['recent_activity'] ?? []),
    );
  }
}
