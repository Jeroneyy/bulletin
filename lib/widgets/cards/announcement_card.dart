import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/announcement_model.dart';
import '../common/status_badge.dart';

class AnnouncementCard extends StatefulWidget {
  final AnnouncementModel announcement;
  final bool isStaff;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTogglePublish;
  final VoidCallback? onTogglePin;

  const AnnouncementCard({super.key, required this.announcement, this.isStaff = false, this.onEdit, this.onDelete, this.onTogglePublish, this.onTogglePin});

  @override
  State<AnnouncementCard> createState() => _AnnouncementCardState();
}

class _AnnouncementCardState extends State<AnnouncementCard> {
  bool _expanded = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.announcement;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: a.isPinned
                ? AppTheme.amber.withValues(alpha: 0.4)
                : (_hovered ? AppTheme.primary.withValues(alpha: 0.3) : AppTheme.border),
          ),
          boxShadow: _hovered ? AppTheme.cardShadow : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (a.isPinned) ...[
                        Icon(Icons.push_pin, size: 16, color: AppTheme.amber),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.title, style: Theme.of(context).textTheme.titleLarge, maxLines: _expanded ? null : 2, overflow: _expanded ? null : TextOverflow.ellipsis),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                StatusBadge.postStatus(a.status),
                                StatusBadge.category(a.category),
                                if (a.priority != 'normal') StatusBadge.priority(a.priority),
                                if (widget.isStaff && !a.isPublished) const StatusBadge(label: 'DRAFT', color: AppTheme.textSecondary),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (widget.isStaff) _buildStaffActions(),
                    ],
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: _buildExpandedContent(),
                    crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 14, color: AppTheme.textSecondary.withValues(alpha: 0.6)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Effective: ${DateFormat('MMM dd, yyyy').format(a.effectiveFrom)}'
                          '${a.effectiveUntil != null ? ' — ${DateFormat('MMM dd, yyyy').format(a.effectiveUntil!)}' : ' — No end date'}',
                          style: Theme.of(context).textTheme.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('by ${a.authorName}', style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    final a = widget.announcement;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (a.imageBase64 != null && a.imageBase64!.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              child: Image.memory(base64Decode(a.imageBase64!.split(',').last), width: double.infinity, height: 200, fit: BoxFit.cover,
                errorBuilder: (_, e, s) => const SizedBox.shrink()),
            ),
            const SizedBox(height: 12),
          ],
          Text(a.content, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildStaffActions() {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 20),
      onSelected: (v) {
        switch (v) {
          case 'edit': widget.onEdit?.call(); break;
          case 'delete': widget.onDelete?.call(); break;
          case 'publish': widget.onTogglePublish?.call(); break;
          case 'pin': widget.onTogglePin?.call(); break;
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18, color: AppTheme.textSecondary), const SizedBox(width: 8), const Text('Edit')])),
        PopupMenuItem(value: 'publish', child: Row(children: [Icon(widget.announcement.isPublished ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: AppTheme.textSecondary), const SizedBox(width: 8), Text(widget.announcement.isPublished ? 'Unpublish' : 'Publish')])),
        PopupMenuItem(value: 'pin', child: Row(children: [Icon(widget.announcement.isPinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18, color: AppTheme.textSecondary), const SizedBox(width: 8), Text(widget.announcement.isPinned ? 'Unpin' : 'Pin')])),
        PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: AppTheme.tertiary), const SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppTheme.tertiary))])),
      ],
    );
  }
}
