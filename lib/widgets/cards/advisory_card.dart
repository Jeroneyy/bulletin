import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/advisory_model.dart';
import '../common/status_badge.dart';

class AdvisoryCard extends StatefulWidget {
  final AdvisoryModel advisory;
  final bool isStaff;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTogglePublish;
  final VoidCallback? onToggleActive;

  const AdvisoryCard({super.key, required this.advisory, this.isStaff = false, this.onEdit, this.onDelete, this.onTogglePublish, this.onToggleActive});

  @override
  State<AdvisoryCard> createState() => _AdvisoryCardState();
}

class _AdvisoryCardState extends State<AdvisoryCard> {
  bool _expanded = false;
  bool _hovered = false;

  Color get _severityColor {
    switch (widget.advisory.severity) {
      case 'critical': return AppTheme.tertiary;
      case 'high': return const Color(0xFFEF4444);
      case 'medium': return AppTheme.amber;
      default: return AppTheme.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.advisory;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: _hovered ? _severityColor.withValues(alpha: 0.4) : AppTheme.border),
        ),
        child: Row(
          children: [
            Container(width: 4, height: 100, decoration: BoxDecoration(color: _severityColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)))),
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: const BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.title, style: Theme.of(context).textTheme.titleLarge, maxLines: _expanded ? null : 2, overflow: _expanded ? null : TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  Wrap(spacing: 6, runSpacing: 6, children: [
                                    StatusBadge.postStatus(a.status),
                                    StatusBadge.severity(a.severity),
                                    StatusBadge.category(a.type),
                                    if (!a.isActive || a.isExpired) const StatusBadge(label: 'INACTIVE', color: AppTheme.textSecondary),
                                    if (widget.isStaff && !a.isPublished) const StatusBadge(label: 'DRAFT', color: AppTheme.textSecondary),
                                  ]),
                                ],
                              ),
                            ),
                            if (widget.isStaff) _buildMenu(),
                          ],
                        ),
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(padding: const EdgeInsets.only(top: 12), child: Text(a.content, style: Theme.of(context).textTheme.bodyLarge)),
                          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 200),
                        ),
                        const SizedBox(height: 8),
                        Row(children: [
                          Icon(Icons.schedule, size: 14, color: AppTheme.textSecondary.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Text('From ${DateFormat('MMM dd, yyyy').format(a.effectiveFrom)}', style: Theme.of(context).textTheme.labelSmall),
                          if (a.effectiveUntil != null) Text(' to ${DateFormat('MMM dd, yyyy').format(a.effectiveUntil!)}', style: Theme.of(context).textTheme.labelSmall),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenu() {
    final a = widget.advisory;
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 20),
      onSelected: (v) {
        if (v == 'edit') widget.onEdit?.call();
        if (v == 'delete') widget.onDelete?.call();
        if (v == 'publish') widget.onTogglePublish?.call();
        if (v == 'active') widget.onToggleActive?.call();
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
        PopupMenuItem(value: 'publish', child: Row(children: [Icon(a.isPublished ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18), const SizedBox(width: 8), Text(a.isPublished ? 'Unpublish' : 'Publish')])),
        PopupMenuItem(value: 'active', child: Row(children: [Icon(a.isActive ? Icons.toggle_off_outlined : Icons.toggle_on_outlined, size: 18), const SizedBox(width: 8), Text(a.isActive ? 'Deactivate' : 'Activate')])),
        PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: AppTheme.tertiary), const SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppTheme.tertiary))])),
      ],
    );
  }
}
