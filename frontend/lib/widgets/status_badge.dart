import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status.toUpperCase()) {
      case 'PRESENT':
        bg = AppTheme.presentBg;
        fg = AppTheme.present;
        label = 'Présent';
        icon = Icons.check_circle_outline;
        break;
      case 'ABSENT':
        bg = AppTheme.absentBg;
        fg = AppTheme.absent;
        label = 'Absent';
        icon = Icons.cancel_outlined;
        break;
      case 'LATE':
        bg = AppTheme.lateBg;
        fg = AppTheme.lateColor;
        label = 'En retard';
        icon = Icons.access_time;
        break;
      case 'EXCUSED':
        bg = AppTheme.excusedBg;
        fg = AppTheme.excused;
        label = 'Justifié';
        icon = Icons.verified_user_outlined;
        break;
      case 'PENDING_TEACHER':
        bg = AppTheme.lateBg;
        fg = AppTheme.lateColor;
        label = 'En attente prof';
        icon = Icons.hourglass_top;
        break;
      case 'PENDING_DIRECTOR':
        bg = AppTheme.excusedBg;
        fg = AppTheme.excused;
        label = 'Arbitrage Direction';
        icon = Icons.account_balance;
        break;
      case 'APPROVED':
        bg = AppTheme.presentBg;
        fg = AppTheme.present;
        label = 'Approuvée';
        icon = Icons.task_alt;
        break;
      case 'REJECTED':
        bg = AppTheme.absentBg;
        fg = AppTheme.absent;
        label = 'Rejetée';
        icon = Icons.highlight_off;
        break;
      case 'SCHEDULED':
        bg = AppTheme.borderSubtle;
        fg = AppTheme.textSecondary;
        label = 'Planifié';
        icon = Icons.calendar_today_outlined;
        break;
      case 'IN_PROGRESS':
        bg = AppTheme.infoBg;
        fg = AppTheme.info;
        label = 'En cours';
        icon = Icons.play_circle_outline;
        break;
      case 'COMPLETED':
        bg = AppTheme.presentBg;
        fg = AppTheme.present;
        label = 'Clôturé';
        icon = Icons.done_all;
        break;
      default:
        bg = AppTheme.borderSubtle;
        fg = AppTheme.textSecondary;
        label = status;
        icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: fontSize + 3, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
