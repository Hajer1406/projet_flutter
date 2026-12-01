import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class KlassStatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const KlassStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;
    String label;
    IconData icon;

    switch (status.toUpperCase()) {
      case 'PRESENT':
        bg = AppTheme.presentBg;
        fg = AppTheme.presentText;
        border = AppTheme.present.withValues(alpha: 0.3);
        label = 'Présent';
        icon = Icons.check_circle_rounded;
        break;
      case 'ABSENT':
        bg = AppTheme.absentBg;
        fg = AppTheme.absentText;
        border = AppTheme.absent.withValues(alpha: 0.3);
        label = 'Absent';
        icon = Icons.cancel_rounded;
        break;
      case 'LATE':
        bg = AppTheme.lateBg;
        fg = AppTheme.lateText;
        border = AppTheme.lateColor.withValues(alpha: 0.3);
        label = 'En retard';
        icon = Icons.schedule_rounded;
        break;
      case 'EXCUSED':
        bg = AppTheme.excusedBg;
        fg = AppTheme.excusedText;
        border = AppTheme.excused.withValues(alpha: 0.3);
        label = 'Justifié';
        icon = Icons.verified_rounded;
        break;
      case 'PENDING_TEACHER':
        bg = AppTheme.lateBg;
        fg = AppTheme.lateText;
        border = AppTheme.lateColor.withValues(alpha: 0.3);
        label = 'En attente prof';
        icon = Icons.hourglass_top_rounded;
        break;
      case 'PENDING_DIRECTOR':
        bg = AppTheme.excusedBg;
        fg = AppTheme.excusedText;
        border = AppTheme.excused.withValues(alpha: 0.3);
        label = 'Arbitrage Direction';
        icon = Icons.gavel_rounded;
        break;
      case 'APPROVED':
        bg = AppTheme.presentBg;
        fg = AppTheme.presentText;
        border = AppTheme.present.withValues(alpha: 0.3);
        label = 'Validée';
        icon = Icons.task_alt_rounded;
        break;
      case 'REJECTED':
        bg = AppTheme.absentBg;
        fg = AppTheme.absentText;
        border = AppTheme.absent.withValues(alpha: 0.3);
        label = 'Rejetée';
        icon = Icons.block_rounded;
        break;
      case 'SCHEDULED':
        bg = AppTheme.borderSubtle;
        fg = AppTheme.textSecondary;
        border = AppTheme.border;
        label = 'Planifié';
        icon = Icons.calendar_today_rounded;
        break;
      case 'IN_PROGRESS':
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        border = const Color(0xFF38BDF8).withValues(alpha: 0.4);
        label = 'En cours';
        icon = Icons.play_circle_fill_rounded;
        break;
      case 'COMPLETED':
        bg = AppTheme.presentBg;
        fg = AppTheme.presentText;
        border = AppTheme.present.withValues(alpha: 0.3);
        label = 'Appel Clôturé';
        icon = Icons.done_all_rounded;
        break;
      default:
        bg = AppTheme.borderSubtle;
        fg = AppTheme.textSecondary;
        border = AppTheme.border;
        label = status;
        icon = Icons.info_outline;
    }

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}
