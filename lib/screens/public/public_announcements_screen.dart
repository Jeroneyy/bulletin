import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/announcement_provider.dart';
import '../../widgets/cards/announcement_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/responsive_builder.dart';

class PublicAnnouncementsScreen extends StatelessWidget {
  const PublicAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnnouncementProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Announcements', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 4),
            Text('Stay updated with the latest barangay announcements', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            // Filters
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search announcements...', prefixIcon: Icon(Icons.search, size: 20)),
                  onChanged: provider.setSearchQuery,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: DropdownButtonFormField<String>(
                  initialValue: provider.filterCategory,
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
                  items: ['All', ...AppConstants.announcementCategories].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => provider.setFilterCategory(v ?? 'All'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            if (provider.isLoading)
              ShimmerLoading.list(count: 4)
            else if (provider.publishedAnnouncements.isEmpty)
              const EmptyState(icon: Icons.campaign_outlined, title: 'No Announcements', subtitle: 'Check back later for updates from your barangay.')
            else
              ...provider.publishedAnnouncements.map((a) => AnnouncementCard(announcement: a)),
          ]),
        ),
      ),
    );
  }
}
