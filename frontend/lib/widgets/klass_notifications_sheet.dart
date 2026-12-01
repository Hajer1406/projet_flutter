import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';

class KlassNotificationsSheet extends StatefulWidget {
  final int userId;

  const KlassNotificationsSheet({super.key, required this.userId});

  static void show(BuildContext context, int userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => KlassNotificationsSheet(userId: userId),
    );
  }

  @override
  State<KlassNotificationsSheet> createState() => _KlassNotificationsSheetState();
}

class _KlassNotificationsSheetState extends State<KlassNotificationsSheet> {
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await SupabaseService().getNotifications(widget.userId);
    if (mounted) {
      setState(() {
        _notifications = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.notifications_active_rounded, color: AppTheme.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      for (var n in _notifications) {
                        n.read = true;
                      }
                    });
                  },
                  child: const Text('Tout marquer lu'),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderSubtle),

          // List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.notifications_none_rounded, size: 48, color: AppTheme.textMuted),
                            SizedBox(height: 12),
                            Text('Aucune notification récente', style: TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: _notifications.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final n = _notifications[index];
                          return _buildNotificationCard(n);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel n) {
    Color iconColor;
    Color iconBg;
    IconData icon;

    switch (n.type) {
      case 'ABSENCE_RECORDED':
        iconColor = AppTheme.absent;
        iconBg = AppTheme.absentBg;
        icon = Icons.event_busy_rounded;
        break;
      case 'CLAIM_UPDATE':
        iconColor = AppTheme.lateColor;
        iconBg = AppTheme.lateBg;
        icon = Icons.mark_chat_unread_rounded;
        break;
      case 'ESCALATION':
        iconColor = AppTheme.excused;
        iconBg = AppTheme.excusedBg;
        icon = Icons.gavel_rounded;
        break;
      case 'THRESHOLD_ALERT':
        iconColor = AppTheme.absent;
        iconBg = AppTheme.absentBg;
        icon = Icons.warning_rounded;
        break;
      default:
        iconColor = AppTheme.primary;
        iconBg = AppTheme.primaryLight;
        icon = Icons.info_rounded;
    }

    return InkWell(
      onTap: () {
        setState(() {
          n.read = true;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: n.read ? Colors.white : AppTheme.primaryLight.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: n.read ? AppTheme.border : AppTheme.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        n.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: n.read ? FontWeight.w600 : FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (!n.read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.message,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
