import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/advisory_provider.dart';
import '../../providers/job_provider.dart';
import '../../widgets/cards/stat_card.dart';
import '../../widgets/common/responsive_builder.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBuilder.isMobile(context);
    final announcements = context.watch<AnnouncementProvider>();
    final events = context.watch<EventProvider>();
    final advisories = context.watch<AdvisoryProvider>();
    final jobs = context.watch<JobProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('Dashboard')) : null,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMobile) ...[
            Text('Dashboard', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 4),
            Text('Overview of your bulletin board', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 28),
          ],
          // Pending approvals banner for admins
          Builder(builder: (ctx) {
            final auth = ctx.watch<AuthProvider>();
            if (!auth.isAdmin || auth.pendingUsers.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.amber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: AppTheme.amber.withValues(alpha: 0.25)),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppTheme.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.person_add, color: AppTheme.amber, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${auth.pendingUsers.length} Pending Registration${auth.pendingUsers.length > 1 ? 's' : ''}', style: const TextStyle(color: AppTheme.amber, fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text('Staff members waiting for your approval', style: Theme.of(ctx).textTheme.bodySmall),
                  ])),
                  const Icon(Icons.arrow_forward_ios, color: AppTheme.amber, size: 14),
                ]),
              ),
            );
          }),
          // Stat cards grid
          LayoutBuilder(builder: (context, constraints) {
            final crossCount = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 500 ? 2 : 2);
            final ratio = constraints.maxWidth > 500 ? 1.6 : 1.4;
            return GridView.count(
              crossAxisCount: crossCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: ratio,
              children: [
                StatCard(label: 'Announcements', value: '${announcements.totalCount}', icon: Icons.campaign, color: AppTheme.primary),
                StatCard(label: 'Events', value: '${events.totalCount}', icon: Icons.event, color: AppTheme.amber),
                StatCard(label: 'Advisories', value: '${advisories.totalCount}', icon: Icons.warning_amber, color: AppTheme.tertiary),
                StatCard(label: 'Job Postings', value: '${jobs.totalCount}', icon: Icons.work, color: AppTheme.secondary),
              ],
            );
          }),
          const SizedBox(height: 28),
          // Quick stats row
          Wrap(spacing: 16, runSpacing: 16, children: [
            _quickStat(context, 'Published', '${announcements.publishedCount}', AppTheme.secondary),
            _quickStat(context, 'Pinned', '${announcements.pinnedCount}', AppTheme.amber),
            _quickStat(context, 'Upcoming Events', '${events.upcomingCount}', AppTheme.info),
            _quickStat(context, 'Active Advisories', '${advisories.activeCount}', AppTheme.tertiary),
            _quickStat(context, 'Active Jobs', '${jobs.activeCount}', AppTheme.secondary),
          ]),
          const SizedBox(height: 28),
          // Recent activity
          Text('Recent Activity', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          _buildRecentActivity(context, announcements, events, advisories, jobs),
        ]),
      ),
    );
  }

  Widget _quickStat(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text('$value ', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }

  Widget _buildRecentActivity(BuildContext context, AnnouncementProvider ap, EventProvider ep, AdvisoryProvider advp, JobProvider jp) {
    // Combine recent items from all modules
    final items = <_ActivityItem>[];
    for (final a in ap.allAnnouncements.take(5)) {
      items.add(_ActivityItem(title: a.title, type: 'Announcement', date: a.createdAt, color: AppTheme.primary, icon: Icons.campaign));
    }
    for (final e in ep.allEvents.take(5)) {
      items.add(_ActivityItem(title: e.title, type: 'Event', date: e.createdAt, color: AppTheme.amber, icon: Icons.event));
    }
    for (final a in advp.allAdvisories.take(5)) {
      items.add(_ActivityItem(title: a.title, type: 'Advisory', date: a.createdAt, color: AppTheme.tertiary, icon: Icons.warning_amber));
    }
    for (final j in jp.allJobs.take(5)) {
      items.add(_ActivityItem(title: j.title, type: 'Job', date: j.createdAt, color: AppTheme.secondary, icon: Icons.work));
    }
    items.sort((a, b) => b.date.compareTo(a.date));

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusLg), border: Border.all(color: AppTheme.border)),
        child: Center(child: Column(children: [
          Icon(Icons.inbox_outlined, size: 48, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text('No activity yet', style: Theme.of(context).textTheme.bodyMedium),
          Text('Create your first post to get started', style: Theme.of(context).textTheme.bodySmall),
        ])),
      );
    }

    return Container(
      decoration: BoxDecoration(color: AppTheme.surfaceVariant, borderRadius: BorderRadius.circular(AppTheme.radiusLg), border: Border.all(color: AppTheme.border)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.take(10).length,
        separatorBuilder: (_, i) => const Divider(height: 1, indent: 52),
        itemBuilder: (_, i) {
          final item = items[i];
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: item.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(item.icon, size: 18, color: item.color),
            ),
            title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary)),
            subtitle: Text(item.type, style: TextStyle(color: item.color, fontSize: 12)),
            trailing: Text(DateFormat('MMM dd').format(item.date), style: Theme.of(context).textTheme.labelSmall),
          );
        },
      ),
    );
  }
}

class _ActivityItem {
  final String title;
  final String type;
  final DateTime date;
  final Color color;
  final IconData icon;
  const _ActivityItem({required this.title, required this.type, required this.date, required this.color, required this.icon});
}
