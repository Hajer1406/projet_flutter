class AuditLogItem {
  final int id;
  final int? userId;
  final String userName;
  final String userRole;
  final String action;
  final String targetType;
  final int? targetId;
  final String details;
  final String createdAt;

  AuditLogItem({
    required this.id,
    this.userId,
    required this.userName,
    required this.userRole,
    required this.action,
    required this.targetType,
    this.targetId,
    required this.details,
    required this.createdAt,
  });

  factory AuditLogItem.fromJson(Map<String, dynamic> json) {
    return AuditLogItem(
      id: json['id'] as int,
      userId: json['user_id'] as int?,
      userName: json['user_name'] as String,
      userRole: json['user_role'] as String,
      action: json['action'] as String,
      targetType: json['target_type'] as String,
      targetId: json['target_id'] as int?,
      details: json['details'] as String,
      createdAt: json['created_at'] as String,
    );
  }
}
