class UserModel {
  final int id;
  final String email;
  final String fullName;
  final String role; // 'student', 'teacher', 'director'
  final String? avatarUrl;
  final String? phone;
  final String? department;
  final int? classGroupId;
  final String? className;
  final String? subGroup; // 'Grp A' ou 'Grp B' pour les séances par groupe
  /// UUID Supabase brut (pour les requêtes DB directes)
  final String? supabaseUid;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    this.phone,
    this.department,
    this.classGroupId,
    this.className,
    this.subGroup,
    this.supabaseUid,
  });

  bool get isStudent => role == 'student';
  bool get isTeacher => role == 'teacher';
  bool get isDirector => role == 'director';

  String get roleLabel {
    switch (role) {
      case 'student':
        return 'Étudiant';
      case 'teacher':
        return 'Enseignant';
      case 'director':
        return 'Direction';
      default:
        return role;
    }
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
      department: json['department'] as String?,
      classGroupId: json['class_group_id'] as int?,
      className: json['class_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
      'avatar_url': avatarUrl,
      'phone': phone,
      'department': department,
      'class_group_id': classGroupId,
      'class_name': className,
    };
  }
}
