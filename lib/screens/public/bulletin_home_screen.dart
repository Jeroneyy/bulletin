import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/advisory_provider.dart';
import '../../providers/job_provider.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/common/responsive_builder.dart';

class BulletinHomeScreen extends StatelessWidget {
  final Function(int) onNavigate;
  const BulletinHomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBuilder.isMobile(context);
    final announcements = context.watch<AnnouncementProvider>();
    final events = context.watch<EventProvider>();
    final advisories = context.watch<AdvisoryProvider>();
    final jobs = context.watch<JobProvider>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Hero section
            _buildHero(context, isMobile, announcements),
            const SizedBox(height: 32),
            // Urgent advisories
            if (advisories.publishedAdvisories.where((a) => a.isActive && (a.severity == 'critical' || a.severity == 'high')).isNotEmpty) ...[
              _buildUrgentAdvisories(context, advisories),
              const SizedBox(height: 32),
            ],
            // Content grid
            if (!isMobile)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: Column(children: [
                  _buildSection(context, 'Latest Announcements', 1, announcements.publishedAnnouncements.take(4).map((a) => _announcementTile(context, a)).toList()),
                  const SizedBox(height: 28),
                  _buildSection(context, 'Job Opportunities', 4, jobs.publishedJobs.take(4).map((j) => _jobTile(context, j)).toList()),
                ])),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: Column(children: [
                  _buildSection(context, 'Upcoming Events', 2, events.publishedEvents.where((e) => e.isUpcoming).take(4).map((e) => _eventTile(context, e)).toList()),
                  const SizedBox(height: 28),
                  _buildSection(context, 'Active Advisories', 3, advisories.publishedAdvisories.where((a) => a.isActive).take(4).map((a) => _advisoryTile(context, a)).toList()),
                ])),
              ])
            else ...[
              _buildSection(context, 'Latest Announcements', 1, announcements.publishedAnnouncements.take(3).map((a) => _announcementTile(context, a)).toList()),
              const SizedBox(height: 24),
              _buildSection(context, 'Upcoming Events', 2, events.publishedEvents.where((e) => e.isUpcoming).take(3).map((e) => _eventTile(context, e)).toList()),
              const SizedBox(height: 24),
              _buildSection(context, 'Active Advisories', 3, advisories.publishedAdvisories.where((a) => a.isActive).take(3).map((a) => _advisoryTile(context, a)).toList()),
              const SizedBox(height: 24),
              _buildSection(context, 'Job Opportunities', 4, jobs.publishedJobs.take(3).map((j) => _jobTile(context, j)).toList()),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, bool isMobile, AnnouncementProvider ap) {
    final pinned = ap.publishedAnnouncements.where((a) => a.isPinned).toList();
    final urgent = ap.publishedAnnouncements.where((a) => a.priority == 'urgent').toList();
    final featured = [...pinned, ...urgent].take(3).toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 24 : 40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1A1145), Color(0xFF0F1629)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
            child: Text('COMMUNITY BULLETIN', style: TextStyle(color: AppTheme.primaryLight, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5))),
        ]),
        SizedBox(height: isMobile ? 16 : 20),
        Text('Stay Informed,\nStay Connected', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: isMobile ? 28 : 36, height: 1.2)),
        const SizedBox(height: 8),
        Text('Your digital source for barangay announcements, events, advisories, and opportunities.', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary)),
        if (featured.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Divider(color: AppTheme.border),
          const SizedBox(height: 16),
          Text('Featured', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 12),
          ...featured.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              if (a.isPinned) Padding(padding: const EdgeInsets.only(right: 6), child: Icon(Icons.push_pin, size: 14, color: AppTheme.amber)),
              if (a.priority == 'urgent') Padding(padding: const EdgeInsets.only(right: 6), child: StatusBadge.priority('urgent')),
              Expanded(child: Text(a.title, style: Theme.of(context).textTheme.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
          )),
        ],
      ]),
    );
  }

  Widget _buildUrgentAdvisories(BuildContext context, AdvisoryProvider ap) {
    final urgent = ap.publishedAdvisories.where((a) => a.isActive && (a.severity == 'critical' || a.severity == 'high')).take(2);
    return Column(children: urgent.map((a) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.tertiary.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Icon(Icons.warning_amber, color: AppTheme.tertiary, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary)),
          Text(a.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ])),
        StatusBadge.severity(a.severity),
      ]),
    )).toList());
  }

  Widget _buildSection(BuildContext context, String title, int tabIndex, List<Widget> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const Spacer(),
        TextButton(onPressed: () => onNavigate(tabIndex), child: const Text('View All')),
      ]),
      const SizedBox(height: 12),
      if (items.isEmpty)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusLg), border: Border.all(color: AppTheme.border)),
          child: Center(child: Text('No items yet', style: Theme.of(context).textTheme.bodyMedium)),
        )
      else
        ...items,
    ]);
  }

  Widget _announcementTile(BuildContext context, dynamic a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusMd), border: Border.all(color: AppTheme.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(a.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (a.isPinned) Icon(Icons.push_pin, size: 14, color: AppTheme.amber),
        ]),
        const SizedBox(height: 4),
        Text(a.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Row(children: [StatusBadge.category(a.category), const Spacer(), Text(DateFormat('MMM dd').format(a.createdAt), style: Theme.of(context).textTheme.labelSmall)]),
      ]),
    );
  }

  Widget _eventTile(BuildContext context, dynamic e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusMd), border: Border.all(color: AppTheme.border)),
      child: Row(children: [
        Container(
          width: 44, padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.amber, Color(0xFFD97706)]), borderRadius: BorderRadius.circular(8)),
          child: Column(children: [
            Text(DateFormat('dd').format(e.eventDate), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            Text(DateFormat('MMM').format(e.eventDate).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(e.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(e.location, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }

  Widget _advisoryTile(BuildContext context, dynamic a) {
    Color sevColor;
    switch (a.severity) { case 'critical': sevColor = AppTheme.tertiary; break; case 'high': sevColor = const Color(0xFFEF4444); break; case 'medium': sevColor = AppTheme.amber; break; default: sevColor = AppTheme.secondary; }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusMd), border: Border.all(color: AppTheme.border)),
      child: Row(children: [
        Container(width: 4, height: 36, decoration: BoxDecoration(color: sevColor, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Row(children: [StatusBadge.severity(a.severity), const SizedBox(width: 6), StatusBadge.category(a.type)]),
        ])),
      ]),
    );
  }

  Widget _jobTile(BuildContext context, dynamic j) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusMd), border: Border.all(color: AppTheme.border)),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Center(child: Text(j.company.isNotEmpty ? j.company[0].toUpperCase() : '?', style: const TextStyle(color: AppTheme.primary, fontSize: 16, fontWeight: FontWeight.w700))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(j.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(j.company, style: Theme.of(context).textTheme.bodySmall),
        ])),
        StatusBadge.jobType(j.type),
      ]),
    );
  }
}
