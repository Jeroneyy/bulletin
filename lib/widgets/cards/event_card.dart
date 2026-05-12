import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/event_model.dart';
import '../common/status_badge.dart';

class EventCard extends StatefulWidget {
  final EventModel event;
  final bool isStaff;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTogglePublish;

  const EventCard({super.key, required this.event, this.isStaff = false, this.onEdit, this.onDelete, this.onTogglePublish});

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _expanded = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: _hovered ? AppTheme.amber.withValues(alpha: 0.4) : AppTheme.border),
          boxShadow: _hovered ? AppTheme.cardShadow : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date badge
                  Container(
                    width: 56,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppTheme.amber, Color(0xFFD97706)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Column(
                      children: [
                        Text(DateFormat('dd').format(e.eventDate), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                        Text(DateFormat('MMM').format(e.eventDate).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.title, style: Theme.of(context).textTheme.titleLarge, maxLines: _expanded ? null : 2, overflow: _expanded ? null : TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6, runSpacing: 6,
                          children: [
                            StatusBadge.postStatus(e.status),
                            StatusBadge.category(e.category),
                            if (widget.isStaff && !e.isPublished) const StatusBadge(label: 'DRAFT', color: AppTheme.textSecondary),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(child: Text(e.location, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 14, color: AppTheme.textSecondary),
                            const SizedBox(width: 4),
                            Text(DateFormat('hh:mm a').format(e.eventDate), style: Theme.of(context).textTheme.bodySmall),
                            if (e.eventEndDate != null) ...[
                              Text(' — ${DateFormat('MMM dd, yyyy • hh:mm a').format(e.eventEndDate!)}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ],
                        ),
                        // Attendees row
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.people_outline, size: 14, color: AppTheme.primaryLight),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                e.attendeesDisplay,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.primaryLight),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        // Expanded content
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: _buildExpandedContent(e),
                          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 200),
                        ),
                      ],
                    ),
                  ),
                  if (widget.isStaff)
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 20),
                      onSelected: (v) {
                        if (v == 'edit') widget.onEdit?.call();
                        if (v == 'delete') widget.onDelete?.call();
                        if (v == 'publish') widget.onTogglePublish?.call();
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                        PopupMenuItem(value: 'publish', child: Row(children: [Icon(e.isPublished ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18), const SizedBox(width: 8), Text(e.isPublished ? 'Unpublish' : 'Publish')])),
                        PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: AppTheme.tertiary), const SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppTheme.tertiary))])),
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

  Widget _buildExpandedContent(EventModel e) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(e.description, style: Theme.of(context).textTheme.bodyLarge),
          // Full attendees display when expanded
          if (e.targetAttendees.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.people, size: 14, color: AppTheme.primaryLight),
                      const SizedBox(width: 6),
                      Text(
                        'Required Attendees',
                        style: TextStyle(
                          color: AppTheme.primaryLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: e.targetAttendees.map((a) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                      ),
                      child: Text(a, style: TextStyle(color: AppTheme.primaryLight, fontSize: 11, fontWeight: FontWeight.w500)),
                    )).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
