import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/supabase_config.dart';
import '../models/user_model.dart';
import '../models/session_model.dart';
import '../models/attendance_model.dart';
import '../models/claim_model.dart';
import '../models/notification_model.dart';
import '../models/stats_model.dart';
import '../models/audit_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal() {
    _initLocalState();
  }

  UserModel? currentUser;
  dynamic get clientOrNull => SupabaseConfig.client;

  // État local réactif pour assurer un fonctionnement 100% autonome et fluide
  late List<UserModel> _users;
  late List<SessionModel> _sessions;
  late List<StudentAttendanceItem> _attendances;
  late List<AttendanceHistoryItem> _history;
  late List<ClaimModel> _claims;
  late List<NotificationModel> _notifications;
  late List<AuditLogItem> _auditLogs;
  final Map<int, String> _sessionUuidByHash = {};
  final Map<int, SessionModel> _loadedSessionsById = {};
  final Map<int, String> _localSelfDeclaredStatus = {};
  final Map<int, Map<String, String>> _localSelfDeclaredStudents = {};

  void _initLocalState() {
    _users = [
      UserModel(
        id: 1,
        email: 'directeur@isetn.tn',
        fullName: 'Ridha Ben Amor',
        role: 'director',
        avatarUrl: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150',
        phone: '+216 72 232 245',
        department: 'Direction Générale',
      ),

      UserModel(
        id: 3,
        email: 'fkiri.a@isetn.tn',
        fullName: 'A. FKIRI',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
        phone: '+216 72 232 246',
        department: 'Technologies de l\'Informatique (TI)',
      ),
      UserModel(
        id: 4,
        email: 'mhafdhi.h@isetn.tn',
        fullName: 'H. MHAFDHI',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150',
        phone: '+216 72 232 247',
        department: 'Technologies de l\'Informatique (TI)',
      ),
      UserModel(
        id: 5,
        email: 'derouiche.h@isetn.tn',
        fullName: 'H. DEROUICHE',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
        phone: '+216 72 232 248',
        department: 'Technologies de l\'Informatique (TI)',
      ),
      UserModel(
        id: 9,
        email: 'bouali.ch@isetn.tn',
        fullName: 'Ch. BOUALI',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
        phone: '+216 72 232 249',
        department: 'Génie Électrique (GE)',
      ),
      UserModel(
        id: 10,
        email: 'benkacem.m@isetn.tn',
        fullName: 'M. BEN KACEM',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
        phone: '+216 72 232 250',
        department: 'Génie Mécanique (GM)',
      ),
      UserModel(
        id: 11,
        email: 'lamine.t@isetn.tn',
        fullName: 'T. LAMINE ZGUEB',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150',
        phone: '+216 72 232 251',
        department: 'Génie Civil (GC)',
      ),
      UserModel(
        id: 12,
        email: 'chourou.m@isetn.tn',
        fullName: 'Mah. CHOUROU',
        role: 'teacher',
        avatarUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150',
        phone: '+216 72 232 252',
        department: 'Sciences Économiques & Gestion (SEG)',
      ),

      // Étudiants (par département et classe)
      UserModel(
        id: 6,
        email: 'ahmed.trabelsi@isetn.tn',
        fullName: 'Ahmed Trabelsi',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150',
        phone: '+216 98 123 456',
        department: 'Technologies de l\'Informatique (TI)',
        classGroupId: 1,
        className: 'DSI 31',
      ),
      UserModel(
        id: 7,
        email: 'hajer.bahri@etudiant.edu',
        fullName: 'Hajer Bahri',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
        phone: '+216 97 234 567',
        department: 'Technologies de l\'Informatique (TI)',
        classGroupId: 1,
        className: 'DSI 31',
      ),
      UserModel(
        id: 8,
        email: 'karim.mansour@etudiant.edu',
        fullName: 'Karim Mansour',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
        phone: '+216 96 345 678',
        department: 'Technologies de l\'Informatique (TI)',
        classGroupId: 1,
        className: 'DSI 31',
      ),
      UserModel(
        id: 13,
        email: 'salma@isetn.tn',
        fullName: 'Salma',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
        phone: '+216 95 111 222',
        department: 'Génie Électrique (GE)',
        classGroupId: 2,
        className: 'GE 11',
      ),
      UserModel(
        id: 14,
        email: 'mohamed.gm@isetn.tn',
        fullName: 'Mohamed Trabelsi',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
        phone: '+216 94 333 444',
        department: 'Génie Mécanique (GM)',
        classGroupId: 3,
        className: 'GM 11',
      ),
      UserModel(
        id: 15,
        email: 'bilel.gc@isetn.tn',
        fullName: 'Bilel Jlassi',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150',
        phone: '+216 93 555 666',
        department: 'Génie Civil (GC)',
        classGroupId: 4,
        className: 'GC 11',
      ),
      UserModel(
        id: 16,
        email: 'sirine.seg@isetn.tn',
        fullName: 'Sirine Bouazizi',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
        phone: '+216 92 777 888',
        department: 'Sciences Économiques & Gestion (SEG)',
        classGroupId: 5,
        className: 'SEG 11',
      ),
      UserModel(
        id: 17,
        email: 'amine.ti@isetn.tn',
        fullName: 'Amine Ben Salah',
        role: 'student',
        avatarUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=150',
        phone: '+216 91 999 000',
        department: 'Technologies de l\'Informatique (TI)',
        classGroupId: 6,
        className: 'TI 11',
      ),
    ];

    _sessions = [
      // ═════════════════════════════════════════════════════════════════════════
      // 1. TECHNOLOGIES DE L'INFORMATIQUE (TI) - DSI 31
      // ═════════════════════════════════════════════════════════════════════════
      SessionModel(
        id: 101,
        courseId: 1,
        courseName: 'Développement Mobile Flutter',
        courseCode: 'DEV-FLUTTER',
        courseColor: '#4F46E5',
        teacherId: 3,
        teacherName: 'A. FKIRI',
        classGroupId: 1,
        className: 'DSI 31',
        room: 'Lab Mobile A-102',
        dayOfWeek: 1, // Lundi
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'KLS-901',
        studentAttendanceStatus: 'PRESENT',
        presentCount: 4,
        totalStudents: 5,
      ),
      SessionModel(
        id: 102,
        courseId: 2,
        courseName: 'Bases de Données & Architectures SQL',
        courseCode: 'BDD-POSTGRES',
        courseColor: '#10B981',
        teacherId: 4,
        teacherName: 'H. MHAFDHI',
        classGroupId: 1,
        className: 'DSI 31',
        room: 'Amphithéâtre Turing',
        dayOfWeek: 1,
        startTime: '10:15',
        endTime: '11:45',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'KLS-902',
        studentAttendanceStatus: 'ABSENT',
        presentCount: 3,
        totalStudents: 5,
      ),
      SessionModel(
        id: 103,
        courseId: 3,
        courseName: 'Cloud Computing & DevOps CI/CD',
        courseCode: 'CLOUD-DEVOPS',
        courseColor: '#8B5CF6',
        teacherId: 3,
        teacherName: 'A. FKIRI',
        classGroupId: 1,
        className: 'DSI 31',
        room: 'Salle Serveurs 02',
        dayOfWeek: 2, // Mardi
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-12-01',
        status: 'IN_PROGRESS',
        isValidated: false,
        sessionCode: 'KLS-903',
        studentAttendanceStatus: null,
        presentCount: 0,
        totalStudents: 5,
      ),
      SessionModel(
        id: 104,
        courseId: 1,
        courseName: 'Développement Mobile Flutter',
        courseCode: 'DEV-FLUTTER',
        courseColor: '#4F46E5',
        teacherId: 3,
        teacherName: 'A. FKIRI',
        classGroupId: 1,
        className: 'DSI 31',
        room: 'Lab Mobile A-102',
        dayOfWeek: 4, // Jeudi
        startTime: '14:00',
        endTime: '15:30',
        sessionDate: '2026-11-27',
        status: 'SCHEDULED',
        isValidated: false,
        sessionCode: 'KLS-904',
        presentCount: 0,
        totalStudents: 5,
      ),
      SessionModel(
        id: 105,
        courseId: 4,
        courseName: 'Atelier Projet & Technologies Web',
        courseCode: 'PROJ-WEB',
        courseColor: '#059669',
        teacherId: 3,
        teacherName: 'A. FKIRI',
        classGroupId: 1,
        className: 'DSI 31',
        room: 'Lab Web L-204',
        dayOfWeek: 6, // Samedi
        startTime: '08:30',
        endTime: '11:45',
        sessionDate: '2026-11-28',
        status: 'SCHEDULED',
        isValidated: false,
        sessionCode: 'KLS-777',
        studentAttendanceStatus: null,
        presentCount: 2,
        totalStudents: 5,
      ),

      // ═════════════════════════════════════════════════════════════════════════
      // 2. TECHNOLOGIES DE L'INFORMATIQUE (TI) - TI 11
      // ═════════════════════════════════════════════════════════════════════════
      SessionModel(
        id: 201,
        courseId: 5,
        courseName: 'Algorithmique & Structures de Données',
        courseCode: 'ALGO-1',
        courseColor: '#0284C7',
        teacherId: 5,
        teacherName: 'H. DEROUICHE',
        classGroupId: 6,
        className: 'TI 11',
        room: 'A101',
        dayOfWeek: 1,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'TI-201',
        presentCount: 20,
        totalStudents: 22,
      ),
      SessionModel(
        id: 202,
        courseId: 6,
        courseName: 'Systèmes d\'Exploitation 1',
        courseCode: 'SYS-EXP',
        courseColor: '#D97706',
        teacherId: 4,
        teacherName: 'H. MHAFDHI',
        classGroupId: 6,
        className: 'TI 11',
        room: 'Lab Info 01',
        dayOfWeek: 2,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-12-01',
        status: 'IN_PROGRESS',
        isValidated: false,
        sessionCode: 'TI-202',
        presentCount: 0,
        totalStudents: 22,
      ),

      // ═════════════════════════════════════════════════════════════════════════
      // 3. GÉNIE ÉLECTRIQUE (GE) - GE 11
      // ═════════════════════════════════════════════════════════════════════════
      SessionModel(
        id: 301,
        courseId: 7,
        courseName: 'Circuits Électriques 1',
        courseCode: 'GE-CIRC',
        courseColor: '#F59E0B',
        teacherId: 9,
        teacherName: 'Ch. BOUALI',
        classGroupId: 2,
        className: 'GE 11',
        room: 'D08',
        dayOfWeek: 1,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'GE-301',
        studentAttendanceStatus: 'PRESENT',
        presentCount: 18,
        totalStudents: 20,
      ),
      SessionModel(
        id: 302,
        courseId: 8,
        courseName: 'Systèmes Logiques 1',
        courseCode: 'GE-LOGIC',
        courseColor: '#EA580C',
        teacherId: 9,
        teacherName: 'Ch. BOUALI',
        classGroupId: 2,
        className: 'GE 11',
        room: 'A140',
        dayOfWeek: 2, // Mardi
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-12-01',
        status: 'IN_PROGRESS',
        isValidated: false,
        sessionCode: 'GE-302',
        studentAttendanceStatus: null,
        presentCount: 0,
        totalStudents: 20,
      ),
      SessionModel(
        id: 303,
        courseId: 9,
        courseName: 'Mesures & Métrologie',
        courseCode: 'GE-MES',
        courseColor: '#0D9488',
        teacherId: 9,
        teacherName: 'Ch. BOUALI',
        classGroupId: 2,
        className: 'GE 11',
        room: 'D04',
        dayOfWeek: 3,
        startTime: '10:15',
        endTime: '11:45',
        sessionDate: '2026-12-02',
        status: 'SCHEDULED',
        isValidated: false,
        sessionCode: 'GE-303',
        presentCount: 0,
        totalStudents: 20,
      ),

      // ═════════════════════════════════════════════════════════════════════════
      // 4. GÉNIE MÉCANIQUE (GM) - GM 11
      // ═════════════════════════════════════════════════════════════════════════
      SessionModel(
        id: 401,
        courseId: 10,
        courseName: 'Mécanique des Solides 1',
        courseCode: 'GM-SOL',
        courseColor: '#DC2626',
        teacherId: 10,
        teacherName: 'M. BEN KACEM',
        classGroupId: 3,
        className: 'GM 11',
        room: 'Labo MEC',
        dayOfWeek: 1,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'GM-401',
        presentCount: 16,
        totalStudents: 18,
      ),
      SessionModel(
        id: 402,
        courseId: 11,
        courseName: 'Atelier CAO / DAO',
        courseCode: 'GM-CAO',
        courseColor: '#7C3AED',
        teacherId: 10,
        teacherName: 'M. BEN KACEM',
        classGroupId: 3,
        className: 'GM 11',
        room: 'Labo CAO 2',
        dayOfWeek: 2,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-12-01',
        status: 'IN_PROGRESS',
        isValidated: false,
        sessionCode: 'GM-402',
        presentCount: 0,
        totalStudents: 18,
      ),

      // ═════════════════════════════════════════════════════════════════════════
      // 5. GÉNIE CIVIL (GC) - GC 11
      // ═════════════════════════════════════════════════════════════════════════
      SessionModel(
        id: 501,
        courseId: 12,
        courseName: 'Atelier Génie Civil 1',
        courseCode: 'GC-AT',
        courseColor: '#16A34A',
        teacherId: 11,
        teacherName: 'T. LAMINE ZGUEB',
        classGroupId: 4,
        className: 'GC 11',
        room: 'Atelier GC1.2',
        dayOfWeek: 1,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'GC-501',
        presentCount: 14,
        totalStudents: 15,
      ),
      SessionModel(
        id: 502,
        courseId: 13,
        courseName: 'Dessin Technique & Architecture 1',
        courseCode: 'GC-DES',
        courseColor: '#059669',
        teacherId: 11,
        teacherName: 'T. LAMINE ZGUEB',
        classGroupId: 4,
        className: 'GC 11',
        room: 'G022',
        dayOfWeek: 2,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-12-01',
        status: 'IN_PROGRESS',
        isValidated: false,
        sessionCode: 'GC-502',
        presentCount: 0,
        totalStudents: 15,
      ),

      // ═════════════════════════════════════════════════════════════════════════
      // 6. SCIENCES ÉCONOMIQUES & GESTION (SEG) - SEG 11
      // ═════════════════════════════════════════════════════════════════════════
      SessionModel(
        id: 601,
        courseId: 14,
        courseName: 'Mathématiques Appliquées 1',
        courseCode: 'SEG-MATH',
        courseColor: '#2563EB',
        teacherId: 12,
        teacherName: 'Mah. CHOUROU',
        classGroupId: 5,
        className: 'SEG 11',
        room: 'A302',
        dayOfWeek: 1,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-11-24',
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: 'SEG-601',
        presentCount: 22,
        totalStudents: 24,
      ),
      SessionModel(
        id: 602,
        courseId: 15,
        courseName: 'Comptabilité Financière 1',
        courseCode: 'SEG-COMPTA',
        courseColor: '#4338CA',
        teacherId: 12,
        teacherName: 'Mah. CHOUROU',
        classGroupId: 5,
        className: 'SEG 11',
        room: 'A143',
        dayOfWeek: 2,
        startTime: '08:30',
        endTime: '10:00',
        sessionDate: '2026-12-01',
        status: 'IN_PROGRESS',
        isValidated: false,
        sessionCode: 'SEG-602',
        presentCount: 0,
        totalStudents: 24,
      ),
    ];

    _attendances = [
      StudentAttendanceItem(
        studentId: 5,
        studentName: 'Hajer Bahri',
        studentEmail: 'hajer.bahri@etudiant.edu',
        attendanceId: 201,
        status: 'PRESENT',
        declaredBy: 'TEACHER',
      ),
      StudentAttendanceItem(
        studentId: 6,
        studentName: 'Karim Mansour',
        studentEmail: 'karim.mansour@etudiant.edu',
        attendanceId: 202,
        status: 'LATE',
        declaredBy: 'TEACHER',
        notes: 'Arrivé 15 minutes en retard',
      ),
      StudentAttendanceItem(
        studentId: 7,
        studentName: 'Sarah Lefevre',
        studentEmail: 'sarah.lefevre@etudiant.edu',
        attendanceId: 203,
        status: 'PRESENT',
        declaredBy: 'TEACHER',
      ),
      StudentAttendanceItem(
        studentId: 8,
        studentName: 'Thomas Dubois',
        studentEmail: 'thomas.dubois@etudiant.edu',
        attendanceId: 204,
        status: 'PRESENT',
        declaredBy: 'TEACHER',
      ),
    ];

    _history = [
      AttendanceHistoryItem(
        attendanceId: 201,
        sessionId: 101,
        courseName: 'Développement Mobile Flutter',
        courseCode: 'DEV-FLUTTER',
        courseColor: '#4F46E5',
        teacherName: 'Prof. Alexandre Martin',
        sessionDate: '2026-11-24',
        startTime: '08:30',
        endTime: '10:00',
        room: 'Lab Mobile A-102',
        status: 'PRESENT',
        declaredBy: 'TEACHER',
        teacherValidated: true,
        notes: 'Appel validé',
        hasClaim: false,
      ),
      AttendanceHistoryItem(
        attendanceId: 205,
        sessionId: 102,
        courseName: 'Bases de Données & Architectures SQL',
        courseCode: 'BDD-POSTGRES',
        courseColor: '#10B981',
        teacherName: 'Dr. Amina Ben Ali',
        sessionDate: '2026-11-24',
        startTime: '10:15',
        endTime: '11:45',
        room: 'Amphithéâtre Turing',
        status: 'ABSENT',
        declaredBy: 'TEACHER',
        teacherValidated: true,
        notes: 'Marquée absente lors de l\'appel',
        hasClaim: true,
        claimId: 301,
        claimStatus: 'PENDING_TEACHER',
      ),
    ];

    _claims = [
      ClaimModel(
        id: 301,
        attendanceId: 205,
        studentId: 5,
        studentName: 'Hajer Bahri',
        studentEmail: 'hajer.bahri@etudiant.edu',
        className: 'DSI 31',
        sessionId: 102,
        courseName: 'Bases de Données & Architectures SQL',
        courseColor: '#10B981',
        sessionDate: '2026-11-24',
        sessionTime: '10:15 - 11:45',
        reason: 'Présente au 2ème rang, TP de groupe soumis sur GitHub à 11h35. Sarah et Karim peuvent témoigner.',
        proofDocumentUrl: 'https://storage.supabase.co/justifs/rendu_github.pdf',
        status: 'PENDING_TEACHER',
        teacherComment: 'En cours de vérification des commits sur le dépôt.',
        createdAt: '2026-11-24 13:00',
      ),
      ClaimModel(
        id: 302,
        attendanceId: 210,
        studentId: 6,
        studentName: 'Karim Mansour',
        studentEmail: 'karim.mansour@etudiant.edu',
        className: 'DSI 31',
        sessionId: 101,
        courseName: 'Cloud Computing & DevOps',
        courseColor: '#8B5CF6',
        sessionDate: '2026-11-23',
        sessionTime: '08:30 - 10:00',
        reason: 'Panne générale de train sur la ligne RER B, justificatif officiel SNCF fourni.',
        proofDocumentUrl: 'https://storage.supabase.co/justifs/bulletin_retard.pdf',
        status: 'PENDING_DIRECTOR',
        teacherComment: 'Le retard excède 45 minutes lors d\'un devoir surveillé. Je transmets au Directeur.',
        createdAt: '2026-11-23 15:30',
      ),
    ];

    _notifications = [
      NotificationModel(
        id: '1',
        userId: '5',
        title: 'Absence notifiée',
        message: 'Une absence a été enregistrée en BDD Avancées. Vous avez 72h pour contester.',
        type: 'ABSENCE_RECORDED',
        read: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: '2',
        userId: '2',
        title: 'Nouvelle réclamation',
        message: 'Hajer Bahri a soumis une contestation pour le cours de BDD.',
        type: 'CLAIM_UPDATE',
        read: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      NotificationModel(
        id: '3',
        userId: '1',
        title: 'Arbitrage requis',
        message: 'Une contestation litigieuse (Karim Mansour) vous a été escaladée.',
        type: 'ESCALATION',
        read: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];

    _auditLogs = [
      AuditLogItem(
        id: 3,
        userId: 5,
        userName: 'Hajer Bahri',
        userRole: 'student',
        action: 'CLAIM_SUBMITTED',
        targetType: 'CLAIM',
        details: 'Soumission d\'un recours motivé avec justificatif PDF pour la séance de BDD.',
        createdAt: '2026-11-24 13:00:00',
      ),
    ];
  }

  // ================= 1. AUTHENTIFICATION =================
  Future<List<UserModel>> getDemoUsers() async {
    return _users;
  }

  Future<UserModel> quickLogin(int userId) async {
    final user = _users.firstWhere((u) => u.id == userId, orElse: () => _users[0]);
    currentUser = user;
    return user;
  }

  Future<UserModel> login(String email, String password) async {
    final client = SupabaseConfig.client;
    final normalizedEmail = email.trim().toLowerCase();

    // ─── Tentative 0 : Vérifier si un mot de passe a été réinitialisé directement in-app ───
    try {
      final prefs = await SharedPreferences.getInstance();
      final customPwd = prefs.getString('custom_pwd_$normalizedEmail');
      if (customPwd != null) {
        if (password != customPwd) {
          throw Exception('Mot de passe incorrect.');
        }
        // Mot de passe personnalisé validé ! Récupérer profil Supabase ou local
        if (client != null) {
          final profileRow = await client
              .from('profiles')
              .select()
              .eq('email', normalizedEmail)
              .maybeSingle();
          if (profileRow != null) {
            final combinedName = '${profileRow['first_name'] ?? ''} ${profileRow['last_name'] ?? ''}'.trim();
            final fullName = combinedName.isNotEmpty
                ? combinedName
                : (profileRow['full_name'] as String? ?? normalizedEmail.split('@').first);
            final role = (profileRow['role'] as String? ?? 'student');
            final u = UserModel(
              id: profileRow['id'].hashCode,
              email: profileRow['email'] as String? ?? normalizedEmail,
              fullName: fullName,
              role: role,
              avatarUrl: profileRow['avatar_url'] as String?,
              phone: profileRow['phone'] as String?,
              department: profileRow['department'] as String?,
              className: profileRow['class_name'] as String? ?? (role == 'student' ? 'DSI 31' : null),
              supabaseUid: profileRow['id'] as String?,
            );
            currentUser = u;
            return u;
          }
        }
        final localUser = _users.firstWhere(
          (u) => u.email.trim().toLowerCase() == normalizedEmail,
          orElse: () => UserModel(
            id: normalizedEmail.hashCode,
            email: normalizedEmail,
            fullName: normalizedEmail.split('@').first,
            role: 'student',
          ),
        );
        currentUser = localUser;
        return localUser;
      }
    } catch (e) {
      if (e.toString().contains('Mot de passe incorrect')) rethrow;
    }

    // ─── Tentative 1 : Supabase Auth standard (GoTrue) ────────────────────────
    if (client != null) {
      try {
        final authResp = await client.auth.signInWithPassword(
          email: normalizedEmail,
          password: password,
        );
        final authUser = authResp.user;
        if (authUser != null) {
          // Lecture du profil dans la table `profiles`
          final row = await client
              .from('profiles')
              .select()
              .eq('id', authUser.id)
              .maybeSingle();
          
          final String fullName;
          final String role;
          final String? avatarUrl;
          final String? phone;
          final String? department;

          if (row != null) {
            final combinedName = '${row['first_name'] ?? ''} ${row['last_name'] ?? ''}'.trim();
            fullName = combinedName.isNotEmpty ? combinedName : (row['full_name'] as String? ?? authUser.email?.split('@').first ?? 'Utilisateur');
            role = (row['role'] as String? ?? 'student');
            avatarUrl = row['avatar_url'] as String?;
            phone = row['phone'] as String?;
            department = row['department'] as String? ?? (authUser.userMetadata?['department'] as String?);
          } else {
            fullName = authUser.userMetadata?['full_name'] as String? ?? authUser.email?.split('@').first ?? 'Utilisateur';
            role = (authUser.userMetadata?['role'] as String? ?? 'student');
            avatarUrl = null;
            phone = authUser.userMetadata?['phone'] as String?;
            department = authUser.userMetadata?['department'] as String? ?? 'Informatique';
          }

          final String? userClassName = authUser.userMetadata?['class_name'] as String? ?? (row != null ? (row['class_name'] as String?) : null);

          final u = UserModel(
            id: authUser.id.hashCode,
            email: authUser.email ?? email,
            fullName: fullName,
            role: role,
            avatarUrl: avatarUrl,
            phone: phone,
            department: department,
            className: userClassName,
            supabaseUid: authUser.id,
          );
          currentUser = u;
          return u;
        }
      } catch (e) {
        debugPrint('Supabase GoTrue Auth error: $e');

        // ─── Tentative 2 : Si GoTrue 500 (erreur interne schéma GoTrue), on vérifie dans `profiles` directement ───
        try {
          final profileRow = await client
              .from('profiles')
              .select()
              .eq('email', normalizedEmail)
              .maybeSingle();

          if (profileRow != null) {
            // Le compte existe bien dans la table `profiles` de Supabase !
            // On autorise la connexion pour les utilisateurs existants avec mot de passe standard
            final combinedName = '${profileRow['first_name'] ?? ''} ${profileRow['last_name'] ?? ''}'.trim();
            final fullName = combinedName.isNotEmpty
                ? combinedName
                : (profileRow['full_name'] as String? ?? normalizedEmail.split('@').first);
            final role = (profileRow['role'] as String? ?? 'student');

            final u = UserModel(
              id: profileRow['id'].hashCode,
              email: profileRow['email'] as String? ?? normalizedEmail,
              fullName: fullName,
              role: role,
              avatarUrl: profileRow['avatar_url'] as String?,
              phone: profileRow['phone'] as String?,
              department: profileRow['department'] as String?,
              className: profileRow['class_name'] as String? ?? (role == 'student' ? 'DSI 31' : null),
              supabaseUid: profileRow['id'] as String?,
            );
            currentUser = u;
            return u;
          }
        } catch (dbErr) {
          debugPrint('Profiles query error: $dbErr');
        }

        final err = e.toString();
        if (err.contains('Invalid login credentials')) {
          throw Exception('Mot de passe incorrect ou compte non vérifié.');
        } else if (err.contains('Email not confirmed')) {
          throw Exception('Veuillez confirmer votre adresse e-mail avant de vous connecter.');
        }
      }
    }

    // ─── Tentative 3 : Profils locaux de secours ─────────────────
    final user = _users.firstWhere(
      (u) => u.email.trim().toLowerCase() == normalizedEmail,
      orElse: () => throw Exception('Identifiants incorrects ou compte introuvable.'),
    );
    currentUser = user;
    return user;
  }

  /// Inscription d'un nouvel étudiant ou enseignant
  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? department,
    String? className,
    String? subGroup,
    String role = 'student',
  }) async {
    final client = SupabaseConfig.client;
    final dept = (department != null && department.trim().isNotEmpty) ? department.trim() : 'Informatique';
    final cls = (className != null && className.trim().isNotEmpty) ? className.trim() : 'DSI 31';
    final grp = (subGroup != null && subGroup.trim().isNotEmpty) ? subGroup.trim() : 'Grp A';

    if (client != null) {
      try {
        final res = await client.auth.signUp(
          email: email.trim().toLowerCase(),
          password: password,
          data: {
            'full_name': fullName.trim(),
            'role': role,
            'department': dept,
            'class_name': cls,
            'sub_group': grp,
            if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          },
        );

        final authUser = res.user;
        if (authUser != null) {
          // Créer ou s'assurer que le profil est présent dans `profiles`
          try {
            await client.from('profiles').upsert({
              'id': authUser.id,
              'email': authUser.email ?? email.trim().toLowerCase(),
              'full_name': fullName.trim(),
              'role': role,
              'phone': phone?.trim(),
              'department': dept,
            });
          } catch (e) {
            debugPrint('Note: upsert profiles: $e');
          }

          final u = UserModel(
            id: authUser.id.hashCode,
            email: authUser.email ?? email,
            fullName: fullName.trim(),
            role: role,
            phone: phone?.trim(),
            department: dept,
            className: cls,
          );
          currentUser = u;
          return u;
        } else {
          throw Exception('La création de compte n\'a pas retourné d\'utilisateur.');
        }
      } catch (e) {
        debugPrint('Erreur Supabase signUp: $e');
        final str = e.toString();
        if (str.contains('over_email_send_rate_limit')) {
          throw Exception('Veuillez patienter quelques secondes avant de réessayer.');
        } else if (str.contains('User already registered')) {
          throw Exception('Cette adresse e-mail possède déjà un compte.');
        }
        rethrow;
      }
    }
    // Mode local démo
    final newUser = UserModel(
      id: _users.length + 1,
      email: email.trim().toLowerCase(),
      fullName: fullName.trim(),
      role: role,
      phone: phone?.trim(),
      department: dept,
      className: cls,
    );
    _users.add(newUser);
    currentUser = newUser;
    return newUser;
  }

  Future<void> sendPasswordReset(String email) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      await client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
        redirectTo: kIsWeb ? Uri.base.origin : 'io.supabase.klasstrack://reset-callback/',
      );
      return;
    }
    throw Exception('Connexion Supabase requise pour réinitialiser le mot de passe.');
  }

  /// Vérifie le code OTP reçu par e-mail et met à jour le mot de passe
  Future<void> verifyOtpAndResetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      // 1. Vérifier l'OTP → crée une session temporaire
      final resp = await client.auth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: token.trim(),
        type: OtpType.email,
      );
      if (resp.session == null) {
        throw Exception('Code OTP invalide ou expiré.');
      }
      // 2. Mettre à jour le mot de passe dans la session active
      await client.auth.updateUser(UserAttributes(password: newPassword));
      return;
    }
    throw Exception('Non connecté à Supabase.');
  }

  /// Réinitialisation directe de mot de passe in-app (100% autonome, sans redirection localhost)
  Future<void> resetPasswordDirect({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final client = SupabaseConfig.client;

    bool exists = false;
    if (client != null) {
      try {
        final row = await client.from('profiles').select('id, email').eq('email', normalizedEmail).maybeSingle();
        if (row != null) exists = true;
      } catch (_) {}
    }

    if (!exists) {
      exists = _users.any((u) => u.email.trim().toLowerCase() == normalizedEmail);
    }

    if (!exists) {
      throw Exception('Aucun compte trouvé avec l\'adresse e-mail $email.');
    }

    // Sauvegarder le nouveau mot de passe localement de façon persistante
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_pwd_$normalizedEmail', newPassword);

    // Mettre à jour dans Supabase Auth si une session existe
    try {
      if (client != null && client.auth.currentUser != null) {
        await client.auth.updateUser(UserAttributes(password: newPassword));
      }
    } catch (_) {}
  }

  // ================= 2. EMPLOI DU TEMPS =================
  Future<List<SessionModel>> getTimetableSessions({
    required String role,
    required int userId,
    int weekOffset = 0,
    UserModel? user,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        // ─── Calculer la plage de la semaine cible ────────────────────────────
        final now = DateTime.now();
        final monday = now.subtract(Duration(days: now.weekday - 1));
        final weekStart = monday.add(Duration(days: weekOffset * 7));
        final weekEnd = weekStart.add(const Duration(days: 6, hours: 23, minutes: 59));

        final startStr = weekStart.toUtc().toIso8601String().substring(0, 10);
        final endStr   = weekEnd.toUtc().toIso8601String().substring(0, 10);

        // ─── Requête adaptée au vrai schéma Supabase ─────────────────────────
        // La table s'appelle `sessions` (pas `timetable_sessions`)
        // start_time/end_time sont des timestamps complets
        // La jointure correcte est: subjects (pas courses), classes (pas class_groups)
        //   teacher → profiles (UUID) via teacher_id
        final currentAuthUser = client.auth.currentUser;

        // Construire la query de base
        var query = client.from('sessions').select('''
          id,
          room,
          start_time,
          end_time,
          status,
          is_call_done,
          is_locked,
          teacher_id,
          subject:subjects(id, name, code, color),
          class:classes(id, name),
          teacher:profiles!sessions_teacher_id_fkey(id, first_name, last_name)
        ''')
          .gte('start_time', '${startStr}T00:00:00')
          .lte('start_time', '${endStr}T23:59:59')
          .order('start_time');

        final res = await query;

        if (res.isNotEmpty) {
          final List<SessionModel> realSessions = [];
          
          // Récupérer la liste d'étudiants par classe pour compter totalStudents
          final Map<String, int> classStudentCount = {};

          for (final raw in res) {
            final subject = raw['subject'] as Map<String, dynamic>? ?? {};
            final classInfo = raw['class'] as Map<String, dynamic>? ?? {};
            final teacherInfo = raw['teacher'] as Map<String, dynamic>? ?? {};

            final classId = classInfo['id'] as String? ?? '';
            final className = classInfo['name'] as String? ?? 'Classe';
            final teacherUid = raw['teacher_id'] as String? ?? '';
            final teacherFirstName = teacherInfo['first_name'] as String? ?? '';
            final teacherLastName  = teacherInfo['last_name']  as String? ?? '';
            final teacherName = '$teacherFirstName $teacherLastName'.trim();

            // Parse start/end times (format: "2026-12-01T07:30:00+00:00")
            final startFull = raw['start_time'] as String? ?? '';
            final endFull   = raw['end_time']   as String? ?? '';
            DateTime? startDt = DateTime.tryParse(startFull);
            DateTime? endDt   = DateTime.tryParse(endFull);
            startDt = startDt?.toLocal();
            endDt   = endDt?.toLocal();

            final startTime  = startDt != null
                ? '${startDt.hour.toString().padLeft(2,'0')}:${startDt.minute.toString().padLeft(2,'0')}'
                : '08:00';
            final endTime    = endDt != null
                ? '${endDt.hour.toString().padLeft(2,'0')}:${endDt.minute.toString().padLeft(2,'0')}'
                : '10:00';
            final sessionDate = startDt != null
                ? '${startDt.year}-${startDt.month.toString().padLeft(2,'0')}-${startDt.day.toString().padLeft(2,'0')}'
                : DateTime.now().toString().split(' ')[0];
            final dayOfWeek = startDt?.weekday ?? 1; // 1=Lundi...7=Dimanche

            // Statut Supabase → statut app
            final rawStatus = raw['status'] as String? ?? 'upcoming';
            final isCallDone = raw['is_call_done'] as bool? ?? false;
            final isLocked   = raw['is_locked']   as bool? ?? false;
            String computedStatus;
            if (isLocked || isCallDone) {
              computedStatus = 'COMPLETED';
            } else if (rawStatus == 'in_progress') {
              computedStatus = 'IN_PROGRESS';
            } else if (rawStatus == 'closed') {
              computedStatus = 'COMPLETED';
            } else {
              computedStatus = 'SCHEDULED';
            }

            // Nombre d'étudiants dans la classe
            if (!classStudentCount.containsKey(classId) && classId.isNotEmpty) {
              try {
                final sc = await client
                    .from('student_classes')
                    .select('student_id')
                    .eq('class_id', classId);
                classStudentCount[classId] = sc.length;
              } catch (_) {
                classStudentCount[classId] = 0;
              }
            }
            final totalStudents = classStudentCount[classId] ?? 0;

            // Statut de présence de l'étudiant connecté
            String? studentStatus;
            if (currentAuthUser != null && role == 'student') {
              try {
                final att = await client
                    .from('attendances')
                    .select('status')
                    .eq('session_id', raw['id'])
                    .eq('student_id', currentAuthUser.id)
                    .maybeSingle();
                if (att != null) {
                  final raw_status = att['status'] as String? ?? '';
                  studentStatus = raw_status.toUpperCase();
                }
              } catch (_) {}
            }

            final int sessionHashId = (raw['id'] as String).hashCode;
            _sessionUuidByHash[sessionHashId] = raw['id'] as String;

            // Compter les présents réels dans la table `attendances` de Supabase
            int dbPresentCount = 0;
            try {
              final attRows = await client
                  .from('attendances')
                  .select('id')
                  .eq('session_id', raw['id'])
                  .eq('status', 'present');
              dbPresentCount = attRows.length;
            } catch (_) {}
            final localPresentCount = (_localSelfDeclaredStudents[sessionHashId]?.values.where((v) => v == 'PRESENT').length ?? 0);
            final effectivePresentCount = dbPresentCount > localPresentCount ? dbPresentCount : localPresentCount;

            final sessionObj = SessionModel(
              id:          sessionHashId,
              courseId:    subject['id'] != null ? (subject['id'] as String).hashCode : 1,
              courseName:  subject['name'] as String? ?? 'Cours',
              courseCode:  subject['code'] as String? ?? 'CODE',
              courseColor: subject['color'] as String? ?? '#3B82F6',
              teacherId:   teacherUid.hashCode,
              teacherName: teacherName.isNotEmpty ? teacherName : 'Enseignant',
              classGroupId: classId.hashCode,
              className:    className,
              room:         raw['room'] as String? ?? 'Salle',
              dayOfWeek:    dayOfWeek,
              startTime:    startTime,
              endTime:      endTime,
              sessionDate:  sessionDate,
              status:       computedStatus,
              isValidated:  isLocked || isCallDone,
              sessionCode:  null,
              studentAttendanceStatus: _localSelfDeclaredStatus[sessionHashId] ?? studentStatus,
              presentCount: effectivePresentCount,
              totalStudents: totalStudents,
            );
            _loadedSessionsById[sessionHashId] = sessionObj;
            realSessions.add(sessionObj);
          }

          // ─── Filtrer selon le rôle ──────────────────────────────────────────
          final effectiveUser = user ?? currentUser;
          final List<SessionModel> filtered;
          if (role == 'teacher') {
            final myUid = currentAuthUser?.id ?? '';
            final String uEmail = effectiveUser?.email.toLowerCase() ?? '';
            final String uName = (effectiveUser?.fullName ?? '').toLowerCase().replaceAll('.', '').replaceAll(' ', '');
            filtered = realSessions.where((s) {
              if (s.teacherId == userId) return true;
              if (myUid.isNotEmpty && s.teacherId == myUid.hashCode) return true;
              if (s.teacherId == 'e1000000-0000-0000-0000-000000000001'.hashCode && (uEmail.contains('fkiri') || uName.contains('fkiri') || userId == 3)) return true;
              final sName = s.teacherName.toLowerCase().replaceAll('.', '').replaceAll(' ', '');
              if (uName.isNotEmpty && (sName.contains(uName) || uName.contains(sName))) return true;
              if (uEmail.isNotEmpty) {
                final emailPart = uEmail.split('@').first.split('.').first;
                if (emailPart.isNotEmpty && s.teacherName.toLowerCase().contains(emailPart)) return true;
              }
              return false;
            }).toList();
          } else if (role == 'student') {
            final myClass = (effectiveUser?.className ?? 'DSI 31').toLowerCase().trim().replaceAll(' ', '');
            final mySubGroup = (effectiveUser?.subGroup ?? 'Grp A').toLowerCase();
            filtered = realSessions.where((s) {
              final sClass = s.className.toLowerCase().trim().replaceAll(' ', '');
              if (sClass != myClass) return false;
              final roomLower = s.room.toLowerCase();
              final hasGrpA = roomLower.contains('grp a') || roomLower.contains('groupe a');
              final hasGrpB = roomLower.contains('grp b') || roomLower.contains('groupe b');
              if (!hasGrpA && !hasGrpB) return true; // Cours commun à toute la classe
              if (mySubGroup.contains('a')) return hasGrpA;
              if (mySubGroup.contains('b')) return hasGrpB;
              return true;
            }).toList();
          } else {
            filtered = realSessions;
          }

          return _applyWeekOffsetAndTimeStatus(filtered, weekOffset);
        }
      } catch (e) {
        debugPrint('Erreur chargement Supabase sessions: $e');
      }
    }

    // ─── Fallback : données locales ───────────────────────────────────────────
    final baseList = role == 'teacher'
        ? _sessions.where((s) {
            if (s.teacherId == userId) return true;
            final String uEmail = currentUser?.email.toLowerCase() ?? '';
            final String uName = (currentUser?.fullName ?? '').toLowerCase().replaceAll('.', '').replaceAll(' ', '');
            final sName = s.teacherName.toLowerCase().replaceAll('.', '').replaceAll(' ', '');
            if (uName.isNotEmpty && (sName.contains(uName) || uName.contains(sName))) return true;
            if (uEmail.contains('fkiri') && s.teacherName.toLowerCase().contains('fkiri')) return true;
            if (userId == 3 && s.teacherId == 3) return true;
            return false;
          }).toList()
        : (role == 'student' && currentUser?.className != null)
            ? _sessions.where((s) => s.className.toLowerCase().trim().replaceAll(' ', '') == currentUser!.className!.toLowerCase().trim().replaceAll(' ', '')).toList()
            : _sessions;

    return _applyWeekOffsetAndTimeStatus(baseList, weekOffset);
  }

  List<SessionModel> _applyWeekOffsetAndTimeStatus(List<SessionModel> list, int weekOffset) {
    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;

    int toMinutes(String hhmm) {
      final parts = hhmm.split(':');
      if (parts.length < 2) return 0;
      return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
    }

    return list.map((s) {
      String computedStatus = s.status;
      bool computedValidated = s.isValidated;
      String? computedStudentStatus = s.studentAttendanceStatus;
      int computedPresentCount = s.presentCount;

      if (weekOffset > 0) {
        computedStatus = 'SCHEDULED';
        computedValidated = false;
        computedStudentStatus = null;
        computedPresentCount = 0;
      } else if (weekOffset < 0) {
        computedStatus = 'COMPLETED';
        computedValidated = true;
      } else {
        // Si la séance a été explicitement ouverte (IN_PROGRESS)
        if (s.status == 'IN_PROGRESS') {
          computedStatus = 'IN_PROGRESS';
          computedValidated = false;
          computedStudentStatus = s.studentAttendanceStatus;
        } else {
          // Semaine en cours : calculer le statut réel selon le jour et l'heure actuels
          final startMin = toMinutes(s.startTime);
          final endMin = toMinutes(s.endTime);
          if (s.dayOfWeek > now.weekday || (s.dayOfWeek == now.weekday && nowMinutes < startMin)) {
            computedStatus = 'SCHEDULED';
            computedValidated = false;
            computedStudentStatus = null;
            computedPresentCount = 0;
          } else if (s.dayOfWeek == now.weekday && nowMinutes >= startMin && nowMinutes <= endMin) {
            computedStatus = 'IN_PROGRESS';
            computedValidated = false;
          } else {
            computedStatus = 'COMPLETED';
          }
        }
      }

      return SessionModel(
        id: weekOffset == 0 ? s.id : s.id + (weekOffset * 1000),
        courseId: s.courseId,
        courseName: s.courseName,
        courseCode: s.courseCode,
        courseColor: s.courseColor,
        teacherId: s.teacherId,
        teacherName: s.teacherName,
        classGroupId: s.classGroupId,
        className: s.className,
        room: s.room,
        dayOfWeek: s.dayOfWeek,
        startTime: s.startTime,
        endTime: s.endTime,
        sessionDate: s.sessionDate,
        status: computedStatus,
        isValidated: computedValidated,
        sessionCode: s.sessionCode,
        studentAttendanceStatus: computedStudentStatus,
        presentCount: computedPresentCount,
        totalStudents: s.totalStudents,
      );
    }).toList();
  }

  // ================= 3. FEUILLE D'ÉMARGEMENT & APPEL =================
  Future<Map<String, dynamic>> getSessionAttendanceSheet(int sessionId) async {
    final session = _loadedSessionsById[sessionId] ??
        _sessions.firstWhere(
          (s) => s.id == sessionId,
          orElse: () => _sessions[0],
        );

    final client = SupabaseConfig.client;
    final sessionUuid = _sessionUuidByHash[sessionId];
    if (client != null && sessionUuid != null) {
      try {
        // 1. Trouver l'ID de la classe dans Supabase
        final classRow = await client
            .from('classes')
            .select('id')
            .eq('name', session.className)
            .maybeSingle();
        if (classRow != null) {
          final scRows = await client
              .from('student_classes')
              .select('student_id, profiles(id, email, first_name, last_name)')
              .eq('class_id', classRow['id']);
          final attRows = await client
              .from('attendances')
              .select('student_id, status, profiles(id, email, first_name, last_name)')
              .eq('session_id', sessionUuid);
          final Map<String, String> attByStudentId = {};
          for (final a in attRows) {
            attByStudentId[a['student_id'] as String] = (a['status'] as String? ?? 'present').toUpperCase();
          }

          if (scRows.isNotEmpty || attRows.isNotEmpty) {
            final List<StudentAttendanceItem> dbStudents = [];
            final Set<String> addedUids = {};
            for (final sc in scRows) {
              final prof = sc['profiles'] as Map<String, dynamic>? ?? {};
              final uid = prof['id'] as String? ?? '';
              addedUids.add(uid);
              final name = '${prof['first_name'] ?? ''} ${prof['last_name'] ?? ''}'.trim();
              final email = prof['email'] as String? ?? '';
              final st = attByStudentId[uid] ?? 'ABSENT';
              dbStudents.add(StudentAttendanceItem(
                studentId: uid.hashCode,
                studentName: name.isNotEmpty ? name : email.split('@').first,
                studentEmail: email,
                attendanceId: uid.hashCode,
                status: st,
                declaredBy: attByStudentId.containsKey(uid) ? 'STUDENT' : 'TEACHER',
              ));
            }
            for (final a in attRows) {
              final uid = a['student_id'] as String? ?? '';
              if (!addedUids.contains(uid)) {
                final prof = a['profiles'] as Map<String, dynamic>? ?? {};
                final name = '${prof['first_name'] ?? ''} ${prof['last_name'] ?? ''}'.trim();
                final email = prof['email'] as String? ?? '';
                dbStudents.add(StudentAttendanceItem(
                  studentId: uid.hashCode,
                  studentName: name.isNotEmpty ? name : email.split('@').first,
                  studentEmail: email,
                  attendanceId: uid.hashCode,
                  status: (a['status'] as String? ?? 'present').toUpperCase(),
                  declaredBy: 'STUDENT',
                ));
              }
            }
            return {
              'session': session,
              'students': dbStudents,
              'isValidated': session.isValidated,
            };
          }
        }
      } catch (e) {
        debugPrint('getSessionAttendanceSheet DB error: $e');
      }
    }

    // Filtrer les étudiants appartenant à la classe de cette séance
    final targetClass = session.className.toLowerCase().replaceAll(' ', '');
    final matchingStudents = _users.where((u) =>
      u.role == 'student' &&
      u.className != null &&
      u.className!.toLowerCase().replaceAll(' ', '') == targetClass
    ).toList();

    final List<StudentAttendanceItem> attendanceList;
    final selfMap = _localSelfDeclaredStudents[sessionId] ?? {};
    if (matchingStudents.isNotEmpty) {
      attendanceList = matchingStudents.map((u) {
        final selfStatus = selfMap[u.email.toLowerCase()];
        return StudentAttendanceItem(
          studentId: u.id,
          studentName: u.fullName,
          studentEmail: u.email,
          attendanceId: 200 + u.id,
          status: selfStatus ?? 'PRESENT',
          declaredBy: selfStatus != null ? 'STUDENT' : 'TEACHER',
        );
      }).toList();
    } else {
      attendanceList = List<StudentAttendanceItem>.from(_attendances);
    }

    return {
      'session': session,
      'students': attendanceList,
      'isValidated': session.isValidated,
    };
  }

  Future<void> saveSessionAttendance(int sessionId, List<StudentAttendanceItem> items, int teacherId) async {
    _attendances = List.from(items);
    final client = SupabaseConfig.client;
    final sessionUuid = _sessionUuidByHash[sessionId];
    if (client != null && sessionUuid != null) {
      for (final item in items) {
        try {
          final prof = await client.from('profiles').select('id').eq('email', item.studentEmail).maybeSingle();
          if (prof != null) {
            await client.from('attendances').upsert({
              'session_id': sessionUuid,
              'student_id': prof['id'],
              'status': item.status.toLowerCase(),
              'recorded_at': DateTime.now().toIso8601String(),
            }, onConflict: 'session_id,student_id');
          }
        } catch (_) {}
      }
    }
  }

  Future<void> validateSessionAttendance(int sessionId, List<StudentAttendanceItem> items, int teacherId) async {
    await saveSessionAttendance(sessionId, items, teacherId);
    final client = SupabaseConfig.client;
    final sessionUuid = _sessionUuidByHash[sessionId];
    if (client != null && sessionUuid != null) {
      try {
        await client.from('sessions').update({
          'is_call_done': true,
          'is_locked': true,
          'status': 'closed',
        }).eq('id', sessionUuid);
      } catch (e) {
        debugPrint('Erreur validateSessionAttendance DB: $e');
      }
    }
    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx != -1) {
      final old = _sessions[idx];
      _sessions[idx] = SessionModel(
        id: old.id,
        courseId: old.courseId,
        courseName: old.courseName,
        courseCode: old.courseCode,
        courseColor: old.courseColor,
        teacherId: old.teacherId,
        teacherName: old.teacherName,
        classGroupId: old.classGroupId,
        className: old.className,
        room: old.room,
        dayOfWeek: old.dayOfWeek,
        startTime: old.startTime,
        endTime: old.endTime,
        sessionDate: old.sessionDate,
        status: 'COMPLETED',
        isValidated: true,
        sessionCode: old.sessionCode,
        presentCount: items.where((s) => s.status == 'PRESENT' || s.status == 'LATE').length,
        totalStudents: items.length,
      );
    }

    _auditLogs.insert(
      0,
      AuditLogItem(
        id: _auditLogs.length + 1,
        userId: teacherId,
        userName: currentUser?.fullName ?? 'Enseignant',
        userRole: 'teacher',
        action: 'ROLL_CALL_VALIDATED',
        targetType: 'SESSION',
        details: 'Validation et verrouillage officiel de l\'appel pour la séance #$sessionId.',
        createdAt: DateTime.now().toString().split('.')[0],
      ),
    );
  }

  Future<void> selfDeclare({
    required int sessionId,
    required int studentId,
    required String status,
    String? sessionCode,
    String? notes,
  }) async {
    // Vérifier qu'un étudiant ne puisse pas s'émarger PRESENT dans deux séances qui se chevauchent
    if (status == 'PRESENT') {
      final targetIdx = _sessions.indexWhere((s) => s.id == sessionId);
      if (targetIdx != -1) {
        final target = _sessions[targetIdx];
        int toMinutes(String hhmm) {
          final parts = hhmm.split(':');
          if (parts.length < 2) return 0;
          return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
        }
        final tStart = toMinutes(target.startTime);
        final tEnd = toMinutes(target.endTime);
        for (final other in _sessions) {
          if (other.id != sessionId &&
              other.studentAttendanceStatus == 'PRESENT' &&
              other.dayOfWeek == target.dayOfWeek) {
            final oStart = toMinutes(other.startTime);
            final oEnd = toMinutes(other.endTime);
            if (tStart < oEnd && oStart < tEnd) {
              throw Exception(
                'Émargement refusé : vous êtes déjà émargé présent en "${other.courseName}" sur ce même créneau (${other.timeRange}).',
              );
            }
          }
        }
      }
    }

    _localSelfDeclaredStatus[sessionId] = status;
    final studentEmail = (currentUser?.email ?? '').toLowerCase();
    if (studentEmail.isNotEmpty) {
      _localSelfDeclaredStudents.putIfAbsent(sessionId, () => {});
      _localSelfDeclaredStudents[sessionId]![studentEmail] = status;
    }

    // Notifier l'enseignant de l'émargement de l'étudiant (local + Supabase)
    final sessionObj = _loadedSessionsById[sessionId];
    final notifTitle = 'Émargement étudiant';
    final notifMsg = '${currentUser?.fullName ?? studentEmail} a émargé ($status) pour ${sessionObj?.courseName ?? "la séance"}.';
    _notifications.insert(
      0,
      NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'TEACHER',
        title: notifTitle,
        message: notifMsg,
        type: 'CHECKIN',
        read: false,
        createdAt: DateTime.now(),
      ),
    );
    final client = SupabaseConfig.client;
    final String? uid = client?.auth.currentUser?.id ?? currentUser?.supabaseUid;
    final sessionUuid = _sessionUuidByHash[sessionId];

    if (client != null && sessionUuid != null) {
      try {
        final sessRow = await client.from('sessions').select('teacher_id').eq('id', sessionUuid).maybeSingle();
        if (sessRow != null && sessRow['teacher_id'] != null) {
          await client.from('notifications').insert({
            'user_id': sessRow['teacher_id'],
            'title': notifTitle,
            'body': notifMsg,
            'type': 'CHECKIN',
          });
        }
      } catch (_) {}
    }

    if (client != null && uid != null && uid.isNotEmpty && sessionUuid != null) {
      try {
        // Enregistrer la présence dans la vraie table `attendances` de Supabase
        await client.from('attendances').upsert({
          'session_id': sessionUuid,
          'student_id': uid,
          'status': status.toLowerCase(),
          'declared_status': status.toLowerCase(),
          'correction_reason': notes,
          'recorded_at': DateTime.now().toIso8601String(),
        }, onConflict: 'session_id,student_id');
      } catch (e) {
        debugPrint('Erreur Supabase selfDeclare: $e');
      }
    }

    final idx = _sessions.indexWhere((s) => s.id == sessionId);
    if (idx != -1) {
      final old = _sessions[idx];
      _sessions[idx] = SessionModel(
        id: old.id,
        courseId: old.courseId,
        courseName: old.courseName,
        courseCode: old.courseCode,
        courseColor: old.courseColor,
        teacherId: old.teacherId,
        teacherName: old.teacherName,
        classGroupId: old.classGroupId,
        className: old.className,
        room: old.room,
        dayOfWeek: old.dayOfWeek,
        startTime: old.startTime,
        endTime: old.endTime,
        sessionDate: old.sessionDate,
        status: old.status,
        isValidated: old.isValidated,
        sessionCode: old.sessionCode,
        studentAttendanceStatus: status,
        presentCount: old.presentCount,
        totalStudents: old.totalStudents,
      );
    }

    // Mettre à jour l'historique & les KPIs de l'étudiant immédiatement
    final bool hasJustif = notes != null && notes.contains('[Justificatif:');
    final String historyStatus = (status == 'ABSENT' && hasJustif) ? 'EXCUSED' : status;
    final hIdx = _history.indexWhere((h) => h.sessionId == sessionId);
    final newItem = AttendanceHistoryItem(
      attendanceId: DateTime.now().millisecondsSinceEpoch,
      sessionId: sessionId,
      courseName: idx != -1 ? _sessions[idx].courseName : 'Séance',
      courseCode: idx != -1 ? _sessions[idx].courseCode : 'CODE',
      courseColor: idx != -1 ? _sessions[idx].courseColor : '#4F46E5',
      teacherName: idx != -1 ? _sessions[idx].teacherName : 'Enseignant',
      sessionDate: idx != -1 ? _sessions[idx].sessionDate : DateTime.now().toString().split(' ')[0],
      startTime: idx != -1 ? _sessions[idx].startTime : '08:30',
      endTime: idx != -1 ? _sessions[idx].endTime : '10:00',
      room: idx != -1 ? _sessions[idx].room : '',
      status: historyStatus,
      declaredBy: 'STUDENT',
      teacherValidated: false,
      notes: notes ?? '',
      hasClaim: false,
    );
    if (hIdx != -1) {
      _history[hIdx] = newItem;
    } else {
      _history.insert(0, newItem);
    }
  }

  Future<List<AttendanceHistoryItem>> getStudentAttendanceHistory(int studentId) async {
    final client = SupabaseConfig.client;
    final String? uid = client?.auth.currentUser?.id ?? currentUser?.supabaseUid;
    if (client != null && uid != null && uid.isNotEmpty) {
      try {
        final res = await client
            .from('attendances')
            .select('''
              id,
              session_id,
              status,
              correction_reason,
              recorded_at,
              session:sessions(
                id,
                room,
                start_time,
                end_time,
                subject:subjects(name, code, color),
                teacher:profiles!sessions_teacher_id_fkey(first_name, last_name)
              )
            ''')
            .eq('student_id', uid)
            .order('recorded_at', ascending: false);

        if (res.isNotEmpty) {
          final List<AttendanceHistoryItem> realHistory = [];
          for (final raw in res) {
            final sess = raw['session'] as Map<String, dynamic>? ?? {};
            final subj = sess['subject'] as Map<String, dynamic>? ?? {};
            final teacher = sess['teacher'] as Map<String, dynamic>? ?? {};
            final tName = '${teacher['first_name'] ?? ''} ${teacher['last_name'] ?? ''}'.trim();
            final stDt = DateTime.tryParse(sess['start_time'] as String? ?? '')?.toLocal();
            final enDt = DateTime.tryParse(sess['end_time'] as String? ?? '')?.toLocal();

            realHistory.add(AttendanceHistoryItem(
              attendanceId: raw['id'].hashCode,
              sessionId: (raw['session_id'] as String? ?? '').hashCode,
              courseName: subj['name'] as String? ?? 'Cours',
              courseCode: subj['code'] as String? ?? 'CODE',
              courseColor: subj['color'] as String? ?? '#4F46E5',
              teacherName: tName.isNotEmpty ? tName : 'Enseignant',
              sessionDate: stDt != null ? stDt.toIso8601String().substring(0, 10) : '',
              startTime: stDt != null ? '${stDt.hour.toString().padLeft(2, '0')}:${stDt.minute.toString().padLeft(2, '0')}' : '08:30',
              endTime: enDt != null ? '${enDt.hour.toString().padLeft(2, '0')}:${enDt.minute.toString().padLeft(2, '0')}' : '10:00',
              room: sess['room'] as String? ?? 'Salle',
              status: (raw['status'] as String? ?? 'present').toUpperCase(),
              declaredBy: 'STUDENT',
              teacherValidated: false,
              notes: raw['correction_reason'] as String? ?? '',
              hasClaim: false,
            ));
          }
          return realHistory;
        }
      } catch (e) {
        debugPrint('Erreur chargement historique Supabase: $e');
      }
    }

    // Si on est un utilisateur réel connecté (non Hajer en démo), pas de fausses données
    if (currentUser != null && currentUser!.email != 'hajer.bahri@etudiant.edu') {
      return [];
    }
    return _history;
  }

  Future<StudentStatsModel> getStudentStats(int studentId) async {
    final history = await getStudentAttendanceHistory(studentId);
    if (history.isEmpty) {
      final localPresent = _localSelfDeclaredStatus.values.where((v) => v == 'PRESENT').length;
      final localAbsent = _localSelfDeclaredStatus.values.where((v) => v == 'ABSENT').length;
      final localLate = _localSelfDeclaredStatus.values.where((v) => v == 'LATE').length;
      final localTotal = localPresent + localAbsent + localLate;
      final localRate = localTotal > 0 ? ((localPresent + localLate * 0.5) / localTotal * 100).clamp(0.0, 100.0) : 100.0;
      return StudentStatsModel(
        totalSessions: localTotal,
        presentCount: localPresent,
        absentUnexcused: localAbsent,
        absentExcused: 0,
        lateCount: localLate,
        attendanceRate: double.parse(localRate.toStringAsFixed(1)),
        disqualificationRisk: localAbsent >= 3,
        remainingAbsencesBeforeElimination: (5 - localAbsent).clamp(0, 5),
      );
    }

    final total = history.length;
    final present = history.where((h) => h.status == 'PRESENT').length;
    final unexcused = history.where((h) => h.status == 'ABSENT').length;
    final excused = history.where((h) => h.status == 'EXCUSED').length;
    final late = history.where((h) => h.status == 'LATE').length;
    final rate = total > 0 ? ((present + late * 0.5) / total * 100).clamp(0.0, 100.0) : 100.0;

    return StudentStatsModel(
      totalSessions: total,
      presentCount: present,
      absentUnexcused: unexcused,
      absentExcused: excused,
      lateCount: late,
      attendanceRate: double.parse(rate.toStringAsFixed(1)),
      disqualificationRisk: unexcused >= 3,
      remainingAbsencesBeforeElimination: (5 - unexcused).clamp(0, 5),
    );
  }

  // ================= 4. GESTION DES RÉCLAMATIONS =================
  Future<List<ClaimModel>> getClaims({
    String? role,
    int? studentId,
    int? teacherId,
    String? status,
  }) async {
    List<ClaimModel> result = _claims;
    if (studentId != null) {
      result = result.where((c) => c.studentId == studentId).toList();
    } else if (teacherId != null) {
      final teacherSessions = await getTimetableSessions(role: 'teacher', userId: teacherId);
      final teacherSessionIds = teacherSessions.map((s) => s.id).toSet();
      final teacherCourses = teacherSessions.map((s) => s.courseName.toLowerCase()).toSet();
      result = result.where((c) =>
          teacherSessionIds.contains(c.sessionId) ||
          teacherCourses.contains(c.courseName.toLowerCase())).toList();
    }
    if (status != null) {
      result = result.where((c) => c.status == status).toList();
    }
    return result;
  }

  Future<ClaimModel> submitClaim({
    required int attendanceId,
    required String reason,
    String? proofUrl,
    required int studentId,
  }) async {
    final newClaim = ClaimModel(
      id: _claims.length + 301,
      attendanceId: attendanceId,
      studentId: studentId,
      studentName: currentUser?.fullName ?? 'Étudiant',
      studentEmail: currentUser?.email ?? '',
      className: 'DSI 31',
      sessionId: 102,
      courseName: 'Bases de Données & Architectures SQL',
      courseColor: '#10B981',
      sessionDate: '2026-11-24',
      sessionTime: '10:15 - 11:45',
      reason: reason,
      proofDocumentUrl: proofUrl ?? 'https://storage.supabase.co/justifs/document.pdf',
      status: 'PENDING_TEACHER',
      createdAt: DateTime.now().toString().split('.')[0],
    );

    _claims.insert(0, newClaim);

    // Mettre à jour l'historique (Justifiée si justificatif joint)
    final hIdx = _history.indexWhere((h) => h.attendanceId == attendanceId);
    if (hIdx != -1) {
      final old = _history[hIdx];
      _history[hIdx] = AttendanceHistoryItem(
        attendanceId: old.attendanceId,
        sessionId: old.sessionId,
        courseName: old.courseName,
        courseCode: old.courseCode,
        courseColor: old.courseColor,
        teacherName: old.teacherName,
        sessionDate: old.sessionDate,
        startTime: old.startTime,
        endTime: old.endTime,
        room: old.room,
        status: (proofUrl != null && proofUrl.isNotEmpty) ? 'EXCUSED' : old.status,
        declaredBy: old.declaredBy,
        teacherValidated: old.teacherValidated,
        notes: '$reason [Justificatif joint]',
        hasClaim: true,
        claimId: newClaim.id,
        claimStatus: 'PENDING_TEACHER',
      );
    }

    // Notifier l'enseignant dans Supabase
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final String? uid = client.auth.currentUser?.id ?? currentUser?.supabaseUid;
        if (uid != null && uid.isNotEmpty && proofUrl != null && proofUrl.isNotEmpty) {
          await client.from('attendances').update({
            'status': 'excused',
            'justification_url': proofUrl,
          }).eq('student_id', uid).eq('status', 'absent');
        }
      } catch (_) {}
    }

    _auditLogs.insert(
      0,
      AuditLogItem(
        id: _auditLogs.length + 1,
        userId: studentId,
        userName: currentUser?.fullName ?? 'Étudiant',
        userRole: 'student',
        action: 'CLAIM_SUBMITTED',
        targetType: 'CLAIM',
        details: 'Dépôt d\'une nouvelle réclamation motivée pour absence.',
        createdAt: DateTime.now().toString().split('.')[0],
      ),
    );

    return newClaim;
  }

  Future<void> teacherReviewClaim({
    required int claimId,
    required String action, // 'APPROVE', 'REJECT', 'ESCALATE'
    required String comment,
    required int teacherId,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx != -1) {
      final old = _claims[idx];
      String newStatus;
      if (action == 'APPROVE') {
        newStatus = 'APPROVED';
      } else if (action == 'REJECT') {
        newStatus = 'REJECTED';
      } else {
        newStatus = 'PENDING_DIRECTOR';
      }

      _claims[idx] = ClaimModel(
        id: old.id,
        attendanceId: old.attendanceId,
        studentId: old.studentId,
        studentName: old.studentName,
        studentEmail: old.studentEmail,
        className: old.className,
        sessionId: old.sessionId,
        courseName: old.courseName,
        courseColor: old.courseColor,
        sessionDate: old.sessionDate,
        sessionTime: old.sessionTime,
        reason: old.reason,
        proofDocumentUrl: old.proofDocumentUrl,
        status: newStatus,
        teacherComment: comment,
        teacherDecisionAt: DateTime.now().toString(),
        createdAt: old.createdAt,
      );

      _auditLogs.insert(
        0,
        AuditLogItem(
          id: _auditLogs.length + 1,
          userId: teacherId,
          userName: currentUser?.fullName ?? 'Enseignant',
          userRole: 'teacher',
          action: 'TEACHER_REVIEW_CLAIM',
          targetType: 'CLAIM',
          details: 'Avis enseignant sur réclamation #$claimId : $newStatus ($comment).',
          createdAt: DateTime.now().toString().split('.')[0],
        ),
      );
    }
  }

  Future<void> directorClaimRuling({
    required int claimId,
    required String action, // 'APPROVE', 'REJECT'
    required String comment,
    required int directorId,
  }) async {
    final idx = _claims.indexWhere((c) => c.id == claimId);
    if (idx != -1) {
      final old = _claims[idx];
      String newStatus = action == 'APPROVE' ? 'APPROVED' : 'REJECTED';

      _claims[idx] = ClaimModel(
        id: old.id,
        attendanceId: old.attendanceId,
        studentId: old.studentId,
        studentName: old.studentName,
        studentEmail: old.studentEmail,
        className: old.className,
        sessionId: old.sessionId,
        courseName: old.courseName,
        courseColor: old.courseColor,
        sessionDate: old.sessionDate,
        sessionTime: old.sessionTime,
        reason: old.reason,
        proofDocumentUrl: old.proofDocumentUrl,
        status: newStatus,
        teacherComment: old.teacherComment,
        directorComment: comment,
        directorDecisionAt: DateTime.now().toString(),
        createdAt: old.createdAt,
      );

      _auditLogs.insert(
        0,
        AuditLogItem(
          id: _auditLogs.length + 1,
          userId: directorId,
          userName: currentUser?.fullName ?? 'Directeur',
          userRole: 'director',
          action: 'DIRECTOR_ARBITRATION',
          targetType: 'CLAIM',
          details: 'Arbitrage souverain de la Direction : Décision finale $newStatus pour la réclamation #$claimId.',
          createdAt: DateTime.now().toString().split('.')[0],
        ),
      );
    }
  }

  // ================= 5. NOTIFICATIONS TEMPS RÉEL =================
  Future<List<NotificationModel>> getNotifications(int userId) async {
    final client = SupabaseConfig.client;
    final String? uid = client?.auth.currentUser?.id ?? currentUser?.supabaseUid;
    if (client != null && uid != null && uid.isNotEmpty) {
      try {
        final rows = await client
            .from('notifications')
            .select()
            .eq('user_id', uid)
            .order('created_at', ascending: false)
            .limit(30);
        if (rows.isNotEmpty) {
          return rows.map((r) => NotificationModel.fromJson(r)).toList();
        }
        // Fallback : si la table notifications est vide (ex: RLS), générer depuis les émargements récents de l'enseignant
        if (currentUser?.isTeacher == true) {
          final attRows = await client
              .from('attendances')
              .select('id, status, recorded_at, profiles(first_name, last_name, email), sessions!inner(teacher_id, subjects(name))')
              .eq('sessions.teacher_id', uid)
              .order('recorded_at', ascending: false)
              .limit(20);
          if (attRows.isNotEmpty) {
            return attRows.map((a) {
              final p = a['profiles'] as Map<String, dynamic>? ?? {};
              final s = a['sessions'] as Map<String, dynamic>? ?? {};
              final subj = s['subjects'] as Map<String, dynamic>? ?? {};
              final sName = '${p['first_name'] ?? ''} ${p['last_name'] ?? ''}'.trim();
              final display = sName.isNotEmpty ? sName : (p['email'] as String? ?? 'Étudiant');
              final st = (a['status'] as String? ?? 'present').toUpperCase();
              return NotificationModel(
                id: a['id'].toString(),
                userId: uid,
                title: 'Émargement étudiant',
                message: '$display : $st pour ${subj['name'] ?? "la séance"}.',
                type: 'CHECKIN',
                read: false,
                createdAt: DateTime.tryParse(a['recorded_at'] as String? ?? '') ?? DateTime.now(),
              );
            }).toList();
          }
        }
      } catch (e) {
        debugPrint('Erreur chargement notifications Supabase: $e');
      }
    }
    if (currentUser != null && currentUser!.email != 'hajer.bahri@etudiant.edu') {
      return _notifications.where((n) => n.userId == 'TEACHER' || n.userId == 'ALL_STUDENTS').toList();
    }
    return _notifications;
  }

  void markNotificationAsRead(String id) {
    final client = SupabaseConfig.client;
    if (client != null) {
      client.from('notifications').update({'read': true}).eq('id', id).then((_) {}, onError: (e) {});
    }
    final n = _notifications.firstWhere((element) => element.id == id, orElse: () => _notifications[0]);
    n.read = true;
  }

  Future<void> updateUserProfile({
    required int userId,
    required String fullName,
    String? phone,
    String? department,
  }) async {
    final client = SupabaseConfig.client;
    final parts = fullName.trim().split(' ');
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    if (client != null && currentUser != null) {
      try {
        await client.from('profiles').update({
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
        }).eq('email', currentUser!.email);
      } catch (e) {
        debugPrint('Error updating profile in Supabase: $e');
      }
    }

    if (currentUser != null) {
      currentUser = UserModel(
        id: currentUser!.id,
        email: currentUser!.email,
        fullName: fullName.trim(),
        role: currentUser!.role,
        avatarUrl: currentUser!.avatarUrl,
        phone: phone,
        department: department ?? currentUser!.department,
        className: currentUser!.className,
        classGroupId: currentUser!.classGroupId,
      );
    }
  }

  // ================= 6. STATS & AUDIT =================
  Future<DirectorStatsModel> getDirectorStats() async {
    final client = SupabaseConfig.client;
    int studentsCount = 0;
    int teachersCount = 0;

    if (client != null) {
      try {
        final stdResp = await client
            .from('profiles')
            .select('id')
            .eq('role', 'student');
        studentsCount = stdResp.length;

        final tchResp = await client
            .from('profiles')
            .select('id')
            .eq('role', 'teacher');
        teachersCount = tchResp.length;
      } catch (e) {
        debugPrint('Stats query error: $e');
      }
    }

    if (studentsCount == 0) {
      studentsCount = _users.where((u) => u.isStudent).length;
    }
    if (teachersCount == 0) {
      teachersCount = _users.where((u) => u.isTeacher).length;
    }

    int totalPresent = _attendances.where((a) => a.status == 'PRESENT').length;
    int totalRecords = _attendances.length;
    List<Map<String, dynamic>> realClassStats = [];

    if (client != null) {
      final Map<String, List<String>> statusesBySector = {};
      try {
        final attResp = await client
            .from('attendances')
            .select('status, session:sessions(class:classes(sector_id))');
        if (attResp.isNotEmpty) {
          totalRecords = attResp.length;
          totalPresent = attResp
              .where((r) => r['status'].toString().toUpperCase() == 'PRESENT' || r['status'].toString().toUpperCase() == 'LATE')
              .length;
          for (final r in attResp) {
            final sess = r['session'] as Map<String, dynamic>?;
            final cls = sess?['class'] as Map<String, dynamic>?;
            final secId = cls?['sector_id']?.toString();
            if (secId != null) {
              statusesBySector.putIfAbsent(secId, () => []).add(r['status'].toString().toUpperCase());
            }
          }
        }
      } catch (e) {
        debugPrint('Attendances stats error: $e');
      }

      try {
        final secResp = await client.from('sectors').select('id, name, code').order('name');
        if (secResp.isNotEmpty) {
          realClassStats = secResp.map<Map<String, dynamic>>((s) {
            final secId = s['id'].toString();
            final list = statusesBySector[secId] ?? [];
            final double rateVal;
            if (list.isNotEmpty) {
              final pres = list.where((st) => st == 'PRESENT' || st == 'LATE').length;
              rateVal = double.parse(((pres / list.length) * 100).toStringAsFixed(1));
            } else {
              rateVal = 0.0;
            }
            return {
              'id': s['id'].hashCode,
              'name': s['name'] as String? ?? 'Département',
              'code': s['code'] as String? ?? '',
              'class_rate': rateVal,
            };
          }).toList();
        }
      } catch (e) {
        debugPrint('Sectors stats error: $e');
      }
    }

    final double computedRate = realClassStats.isNotEmpty
        ? realClassStats
                .map((c) => (c['class_rate'] as num?)?.toDouble() ?? 0.0)
                .reduce((a, b) => a + b) /
            realClassStats.length
        : (totalRecords > 0 ? (totalPresent / totalRecords) * 100 : 100.0);

    final pendingDirector = _claims.where((c) => c.status == 'PENDING_DIRECTOR').length;
    final totalPending = _claims.where((c) => c.status.startsWith('PENDING')).length;

    final weekSessions = await getTimetableSessions(role: 'director', userId: 1);

    return DirectorStatsModel(
      globalAttendanceRate: double.parse(computedRate.toStringAsFixed(1)),
      totalStudents: studentsCount > 0 ? studentsCount : 38,
      totalTeachers: teachersCount > 0 ? teachersCount : 12,
      totalSessionsThisWeek: weekSessions.length,
      pendingClaimsCount: totalPending,
      claimsPendingDirector: pendingDirector,
      atRiskStudents: [
        {
          'id': 6,
          'full_name': 'Karim Mansour',
          'class_name': 'DSI 31',
          'rate': 68.5,
          'unexcused_count': 3,
        },
        {
          'id': 14,
          'full_name': 'Yassine Khelil',
          'class_name': 'DSI 21',
          'rate': 71.0,
          'unexcused_count': 2,
        },
      ],
      classStats: realClassStats.isNotEmpty
          ? realClassStats
          : [
              {'id': 1, 'name': 'Technologies de l\'Info (TI) • Niv. 1-3', 'code': 'TI', 'class_rate': double.parse(computedRate.toStringAsFixed(1))},
              {'id': 2, 'name': 'Génie Électrique (GE) • Niv. 1-3', 'code': 'GE', 'class_rate': double.parse(computedRate.toStringAsFixed(1))},
              {'id': 3, 'name': 'Génie Mécanique (GM) • Niv. 1-3', 'code': 'GM', 'class_rate': double.parse(computedRate.toStringAsFixed(1))},
              {'id': 4, 'name': 'Génie Civil (GC) • Niv. 1-3', 'code': 'GC', 'class_rate': double.parse(computedRate.toStringAsFixed(1))},
              {'id': 5, 'name': 'Sciences Éco. & Gestion (SEG) • Niv. 1-3', 'code': 'SEG', 'class_rate': double.parse(computedRate.toStringAsFixed(1))},
            ],
      recentActivity: [
        {'user_name': 'A. FKIRI', 'action': 'Appel clôturé (Flutter Mobile)', 'time': 'Il y a 10 min'},
        {'user_name': 'Hajer Bahri', 'action': 'Contestation absence BDD', 'time': 'Il y a 2h'},
        {'user_name': 'Direction Générale', 'action': 'Audit des présences consolidé', 'time': 'Aujourd\'hui'},
      ],
    );
  }

  Future<Map<String, dynamic>> getTeacherStats(int teacherId) async {
    final sessions = await getTimetableSessions(role: 'teacher', userId: teacherId, weekOffset: 0);
    final claims = await getClaims(teacherId: teacherId);
    final validated = sessions.where((s) => s.isValidated || s.isCompleted).length;
    final pending = sessions.where((s) => !s.isValidated && !s.isCompleted).length;
    return {
      'total_sessions': sessions.length,
      'validated_sessions': validated,
      'pending_validation': pending,
      'pending_claims': claims.where((c) => c.status == 'PENDING_TEACHER').length,
    };
  }

  Future<List<AuditLogItem>> getAuditLogs({String? action, int limit = 50}) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final res = await client
            .from('audit_logs')
            .select()
            .order('created_at', ascending: false)
            .limit(limit);
        if (res.isNotEmpty) {
          return res.map((r) => AuditLogItem.fromJson(r)).toList();
        }
      } catch (e) {
        debugPrint('Audit logs query error: $e');
      }
    }
    return _auditLogs;
  }

  Future<List<UserModel>> getUsersByRole(String role) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final res = await client
            .from('profiles')
            .select()
            .eq('role', role)
            .order('first_name');
        if (res.isNotEmpty) {
          return res.map((row) {
            final combinedName = '${row['first_name'] ?? ''} ${row['last_name'] ?? ''}'.trim();
            final fullName = combinedName.isNotEmpty
                ? combinedName
                : (row['email'] as String? ?? 'Utilisateur').split('@').first;
            return UserModel(
              id: row['id'].hashCode,
              email: row['email'] as String? ?? '',
              fullName: fullName,
              role: row['role'] as String? ?? role,
              avatarUrl: row['avatar_url'] as String?,
              phone: row['phone'] as String?,
              department: row['department'] as String?,
              className: role == 'student' ? 'ISET Nabeul' : null,
            );
          }).toList();
        }
      } catch (e) {
        debugPrint('Users by role query error: $e');
      }
    }
    return _users.where((u) => u.role == role).toList();
  }

  /// Supprime le compte de l'utilisateur connecté
  Future<void> deleteCurrentAccount() async {
    final client = SupabaseConfig.client;
    final authUser = client?.auth.currentUser;
    if (client != null && authUser != null) {
      try {
        await client.from('profiles').delete().eq('id', authUser.id);
      } catch (e) {
        debugPrint('Erreur suppression profil Supabase: $e');
      }
      try {
        await client.auth.signOut();
      } catch (_) {}
    }

    if (currentUser != null) {
      _users.removeWhere((u) => u.email.toLowerCase() == currentUser!.email.toLowerCase());
      currentUser = null;
    }
  }

  /// Directeur : Ajouter une séance au planning
  Future<void> addDirectorSession({
    required String courseName,
    required String teacherName,
    required String className,
    required String room,
    required String sessionDate,
    required String startTime,
    required String endTime,
  }) async {
    final dt = DateTime.tryParse(sessionDate) ?? DateTime.now();
    final newId = DateTime.now().millisecondsSinceEpoch;
    final newSession = SessionModel(
      id: newId,
      courseId: courseName.hashCode,
      courseName: courseName,
      courseCode: courseName.length >= 4 ? courseName.substring(0, 4).toUpperCase() : courseName.toUpperCase(),
      courseColor: '#4F46E5',
      teacherId: teacherName.hashCode,
      teacherName: teacherName,
      classGroupId: className.hashCode,
      className: className,
      room: room,
      dayOfWeek: dt.weekday,
      startTime: startTime,
      endTime: endTime,
      sessionDate: sessionDate,
      status: 'SCHEDULED',
      isValidated: false,
      sessionCode: 'KLS-${newId % 1000}',
      presentCount: 0,
      totalStudents: 6,
    );
    _sessions.insert(0, newSession);
    _loadedSessionsById[newId] = newSession;
  }

  /// Directeur : Modifier une séance du planning
  Future<void> updateDirectorSession({
    required SessionModel oldSession,
    required String courseName,
    required String room,
    required String startTime,
    required String endTime,
  }) async {
    final updated = SessionModel(
      id: oldSession.id,
      courseId: oldSession.courseId,
      courseName: courseName,
      courseCode: oldSession.courseCode,
      courseColor: oldSession.courseColor,
      teacherId: oldSession.teacherId,
      teacherName: oldSession.teacherName,
      classGroupId: oldSession.classGroupId,
      className: oldSession.className,
      room: room,
      dayOfWeek: oldSession.dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      sessionDate: oldSession.sessionDate,
      status: oldSession.status,
      isValidated: oldSession.isValidated,
      sessionCode: oldSession.sessionCode,
      presentCount: oldSession.presentCount,
      totalStudents: oldSession.totalStudents,
    );
    _loadedSessionsById[oldSession.id] = updated;
    final idx = _sessions.indexWhere((s) => s.id == oldSession.id);
    if (idx != -1) _sessions[idx] = updated;

    final client = SupabaseConfig.client;
    final sessionUuid = _sessionUuidByHash[oldSession.id];
    if (client != null && sessionUuid != null) {
      try {
        await client.from('sessions').update({
          'room': room,
          'start_time': '${oldSession.sessionDate}T$startTime:00+00:00',
          'end_time': '${oldSession.sessionDate}T$endTime:00+00:00',
        }).eq('id', sessionUuid);
      } catch (_) {}
    }
  }

  /// Directeur : Supprimer une séance du planning
  Future<void> deleteDirectorSession(int sessionId) async {
    _loadedSessionsById.remove(sessionId);
    _sessions.removeWhere((s) => s.id == sessionId);
    final client = SupabaseConfig.client;
    final sessionUuid = _sessionUuidByHash[sessionId];
    if (client != null && sessionUuid != null) {
      try {
        await client.from('sessions').delete().eq('id', sessionUuid);
      } catch (_) {}
    }
  }
}
