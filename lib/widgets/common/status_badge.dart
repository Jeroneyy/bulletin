import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;

  const StatusBadge({super.key, required this.label, this.color, this.icon});

  factory StatusBadge.priority(String priority) {
    Color c;
    switch (priority) {
      case 'urgent': c = AppTheme.tertiary; break;
      case 'important': c = AppTheme.amber; break;
      default: c = AppTheme.secondary;
    }
    return StatusBadge(label: priority.toUpperCase(), color: c);
  }

  factory StatusBadge.severity(String severity) {
    Color c;
    switch (severity) {
      case 'critical': c = AppTheme.tertiary; break;
      case 'high': c = const Color(0xFFEF4444); break;
      case 'medium': c = AppTheme.amber; break;
      default: c = AppTheme.secondary;
    }
    return StatusBadge(label: severity.toUpperCase(), color: c);
  }

  factory StatusBadge.category(String category) {
    return StatusBadge(label: category, color: AppTheme.info);
  }

  factory StatusBadge.jobType(String type) {
    Color c;
    switch (type) {
      case 'Full-time': c = AppTheme.secondary; break;
      case 'Part-time': c = AppTheme.info; break;
      case 'Contract': c = AppTheme.amber; break;
      default: c = AppTheme.primaryLight;
    }
    return StatusBadge(label: type, color: c);
  }

  /// Creates a status badge for post lifecycle: Soon, Ongoing, or Ended.
  factory StatusBadge.postStatus(String status) {
    Color c;
    IconData ic;
    switch (status) {
      case 'Soon':
        c = AppTheme.info;
        ic = Icons.schedule;
        break;
      case 'Ongoing':
        c = AppTheme.secondary;
        ic = Icons.play_circle_outline;
        break;
      case 'Ended':
        c = AppTheme.textSecondary;
        ic = Icons.stop_circle_outlined;
        break;
      default:
        c = AppTheme.textSecondary;
        ic = Icons.info_outline;
    }
    return StatusBadge(label: status.toUpperCase(), color: c, icon: ic);
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = color ?? AppTheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: badgeColor),
            const SizedBox(width: 4),
          ],
          Text(label, style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
        ],
      ),
    );
  }
}
