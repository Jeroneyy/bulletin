import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/job_model.dart';
import '../common/status_badge.dart';

class JobCard extends StatefulWidget {
  final JobModel job;
  final bool isStaff;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTogglePublish;

  const JobCard({super.key, required this.job, this.isStaff = false, this.onEdit, this.onDelete, this.onTogglePublish});

  @override
  State<JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<JobCard> {
  bool _expanded = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final j = widget.job;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(color: _hovered ? AppTheme.secondary.withValues(alpha: 0.4) : AppTheme.border),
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
                      // Company initial
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                        child: Center(child: Text(j.company.isNotEmpty ? j.company[0].toUpperCase() : '?', style: TextStyle(color: AppTheme.primary, fontSize: 20, fontWeight: FontWeight.w700))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(j.title, style: Theme.of(context).textTheme.titleLarge, maxLines: _expanded ? null : 2, overflow: _expanded ? null : TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(j.company, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      if (widget.isStaff) _buildMenu(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    StatusBadge.postStatus(j.status),
                    StatusBadge.jobType(j.type),
                    if (j.salary != null && j.salary!.isNotEmpty) StatusBadge(label: j.salary!, color: AppTheme.secondary),
                    if (widget.isStaff && !j.isPublished) const StatusBadge(label: 'DRAFT', color: AppTheme.textSecondary),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(child: Text(j.location, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.schedule, size: 14, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text('Effective: ${DateFormat('MMM dd, yyyy').format(j.effectiveFrom)}', style: Theme.of(context).textTheme.labelSmall),
                    if (j.deadline != null) ...[
                      Text(' — Deadline: ${DateFormat('MMM dd, yyyy').format(j.deadline!)}', style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ]),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Description', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(j.description, style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 12),
                        Text('Requirements', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(j.requirements, style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 12),
                        Text('Contact', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(j.contactInfo, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.primary)),
                      ]),
                    ),
                    crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenu() {
    final j = widget.job;
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: AppTheme.textSecondary, size: 20),
      onSelected: (v) {
        if (v == 'edit') widget.onEdit?.call();
        if (v == 'delete') widget.onDelete?.call();
        if (v == 'publish') widget.onTogglePublish?.call();
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
        PopupMenuItem(value: 'publish', child: Row(children: [Icon(j.isPublished ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18), const SizedBox(width: 8), Text(j.isPublished ? 'Unpublish' : 'Publish')])),
        PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: AppTheme.tertiary), const SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppTheme.tertiary))])),
      ],
    );
  }
}
