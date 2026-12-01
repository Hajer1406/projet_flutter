import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/session_model.dart';
import '../models/attendance_model.dart';
import '../models/claim_model.dart';
import '../models/stats_model.dart';
import '../models/audit_model.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Détection dynamique de l'hôte selon la plateforme (Web, Windows, Android Emulator)
  String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    } else {
      return 'http://127.0.0.1:8000';
    }
  }

  UserModel? currentUser;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // 1. AUTHENTIFICATION
  Future<List<UserModel>> getDemoUsers() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/auth/demo-users'), headers: _headers);
      if (res.statusCode == 200) {
        final List list = jsonDecode(utf8.decode(res.bodyBytes));
        return list.map((e) => UserModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('API Error getDemoUsers: $e');
    }
    return [];
  }

  Future<UserModel> quickLogin(int userId) async {
    final res = await http.post(Uri.parse('$baseUrl/api/auth/quick-login/$userId'), headers: _headers);
    if (res.statusCode == 200) {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      currentUser = UserModel.fromJson(data['user']);
      return currentUser!;
    }
    throw Exception('Échec de connexion rapide : ${res.body}');
  }

  Future<UserModel> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      currentUser = UserModel.fromJson(data['user']);
      return currentUser!;
    }
    throw Exception('Identifiants invalides');
  }

  // 2. EMPLOI DU TEMPS
  Future<List<SessionModel>> getTimetableSessions({
    required String role,
    required int userId,
    int weekOffset = 0,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/timetable/sessions?role=$role&user_id=$userId&week_offset=$weekOffset');
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        final List sessionsJson = data['sessions'];
        return sessionsJson.map((e) => SessionModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('API Error getTimetableSessions: $e');
    }
    return [];
  }

  // 3. PRÉSENCES & ÉMARGEMENT
  Future<Map<String, dynamic>> getSessionAttendanceSheet(int sessionId) async {
    final res = await http.get(Uri.parse('$baseUrl/api/attendance/session/$sessionId'), headers: _headers);
    if (res.statusCode == 200) {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      final session = SessionModel.fromJson(data['session']);
      final List studentsJson = data['students'];
      final students = studentsJson.map((e) => StudentAttendanceItem.fromJson(e)).toList();
      return {
        'session': session,
        'students': students,
        'isValidated': data['is_validated'] as bool? ?? false,
      };
    }
    throw Exception('Erreur chargement feuille d\'émargement');
  }

  Future<void> saveSessionAttendance(int sessionId, List<StudentAttendanceItem> items, int teacherId) async {
    final body = jsonEncode({
      'records': items.map((e) => e.toUpdateJson()).toList(),
    });
    final res = await http.post(
      Uri.parse('$baseUrl/api/attendance/session/$sessionId/bulk-save?teacher_id=$teacherId'),
      headers: _headers,
      body: body,
    );
    if (res.statusCode != 200) {
      throw Exception('Erreur de sauvegarde de l\'appel');
    }
  }

  Future<void> validateSessionAttendance(int sessionId, List<StudentAttendanceItem> items, int teacherId) async {
    final body = jsonEncode({
      'records': items.map((e) => e.toUpdateJson()).toList(),
    });
    final res = await http.post(
      Uri.parse('$baseUrl/api/attendance/session/$sessionId/validate?teacher_id=$teacherId'),
      headers: _headers,
      body: body,
    );
    if (res.statusCode != 200) {
      throw Exception('Erreur lors de la validation officielle');
    }
  }

  Future<void> selfDeclare({
    required int sessionId,
    required int studentId,
    required String status,
    String? sessionCode,
    String? notes,
  }) async {
    final body = jsonEncode({
      'session_id': sessionId,
      'student_id': studentId,
      'status': status,
      'session_code': sessionCode,
      'notes': notes,
    });
    final res = await http.post(
      Uri.parse('$baseUrl/api/attendance/self-declare'),
      headers: _headers,
      body: body,
    );
    if (res.statusCode != 200) {
      throw Exception('Erreur d\'auto-émargement');
    }
  }

  Future<List<AttendanceHistoryItem>> getStudentAttendanceHistory(int studentId) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/attendance/student/$studentId'), headers: _headers);
      if (res.statusCode == 200) {
        final List list = jsonDecode(utf8.decode(res.bodyBytes));
        return list.map((e) => AttendanceHistoryItem.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('API Error getStudentAttendanceHistory: $e');
    }
    return [];
  }

  Future<StudentStatsModel> getStudentStats(int studentId) async {
    final res = await http.get(Uri.parse('$baseUrl/api/stats/student/$studentId'), headers: _headers);
    if (res.statusCode == 200) {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      return StudentStatsModel.fromJson(data);
    }
    return StudentStatsModel(
      totalSessions: 0,
      presentCount: 0,
      absentUnexcused: 0,
      absentExcused: 0,
      lateCount: 0,
      attendanceRate: 100.0,
      disqualificationRisk: false,
      remainingAbsencesBeforeElimination: 5,
    );
  }

  // 4. RÉCLAMATIONS & CONTESTATIONS
  Future<List<ClaimModel>> getClaims({
    String? role,
    int? studentId,
    int? teacherId,
    String? status,
  }) async {
    try {
      String query = '$baseUrl/api/claims?';
      if (role != null) query += 'role=$role&';
      if (studentId != null) query += 'student_id=$studentId&';
      if (teacherId != null) query += 'teacher_id=$teacherId&';
      if (status != null) query += 'status=$status&';

      final res = await http.get(Uri.parse(query), headers: _headers);
      if (res.statusCode == 200) {
        final List list = jsonDecode(utf8.decode(res.bodyBytes));
        return list.map((e) => ClaimModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('API Error getClaims: $e');
    }
    return [];
  }

  Future<ClaimModel> submitClaim({
    required int attendanceId,
    required String reason,
    String? proofUrl,
    required int studentId,
  }) async {
    final body = jsonEncode({
      'attendance_id': attendanceId,
      'reason': reason,
      'proof_document_url': proofUrl,
    });
    final res = await http.post(
      Uri.parse('$baseUrl/api/claims?student_id=$studentId'),
      headers: _headers,
      body: body,
    );
    if (res.statusCode == 200) {
      return ClaimModel.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    }
    throw Exception('Erreur lors du dépôt de la réclamation');
  }

  Future<void> teacherReviewClaim({
    required int claimId,
    required String action, // 'APPROVE', 'REJECT', 'ESCALATE'
    required String comment,
    required int teacherId,
  }) async {
    final body = jsonEncode({
      'action': action,
      'comment': comment,
    });
    final res = await http.put(
      Uri.parse('$baseUrl/api/claims/$claimId/teacher-review?teacher_id=$teacherId'),
      headers: _headers,
      body: body,
    );
    if (res.statusCode != 200) {
      throw Exception('Erreur de traitement enseignant');
    }
  }

  Future<void> directorClaimRuling({
    required int claimId,
    required String action, // 'APPROVE', 'REJECT'
    required String comment,
    required int directorId,
  }) async {
    final body = jsonEncode({
      'action': action,
      'comment': comment,
    });
    final res = await http.put(
      Uri.parse('$baseUrl/api/claims/$claimId/director-ruling?director_id=$directorId'),
      headers: _headers,
      body: body,
    );
    if (res.statusCode != 200) {
      throw Exception('Erreur lors de l\'arbitrage Direction');
    }
  }

  // 5. SUPERVISION DIRECTEUR & ENSEIGNANT & AUDIT
  Future<Map<String, dynamic>> getTeacherStats(int teacherId) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/stats/teacher/$teacherId'), headers: _headers);
      if (res.statusCode == 200) {
        return jsonDecode(utf8.decode(res.bodyBytes));
      }
    } catch (e) {
      debugPrint('API Error getTeacherStats: $e');
    }
    return {
      'total_sessions': 0,
      'validated_sessions': 0,
      'pending_validation': 0,
      'pending_claims': 0,
    };
  }

  Future<DirectorStatsModel> getDirectorStats() async {
    final res = await http.get(Uri.parse('$baseUrl/api/stats/director'), headers: _headers);
    if (res.statusCode == 200) {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      return DirectorStatsModel.fromJson(data);
    }
    throw Exception('Erreur statistiques directeur');
  }

  Future<List<AuditLogItem>> getAuditLogs({String? action, int limit = 50}) async {
    try {
      String query = '$baseUrl/api/audit/logs?limit=$limit';
      if (action != null) query += '&action=$action';
      final res = await http.get(Uri.parse(query), headers: _headers);
      if (res.statusCode == 200) {
        final List list = jsonDecode(utf8.decode(res.bodyBytes));
        return list.map((e) => AuditLogItem.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('API Error getAuditLogs: $e');
    }
    return [];
  }
}
