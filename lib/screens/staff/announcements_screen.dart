import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcement_provider.dart';
import '../../widgets/cards/announcement_card.dart';
import '../../widgets/forms/announcement_form.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/responsive_builder.dart';

class StaffAnnouncementsScreen extends StatelessWidget {
  const StaffAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnnouncementProvider>();
    final auth = context.read<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('Announcements')) : null,
      floatingActionButton: isMobile ? FloatingActionButton(
        onPressed: () => _showForm(context, auth, provider),
        child: const Icon(Icons.add),
      ) : null,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMobile) ...[
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Announcements', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 4),
                Text('${provider.totalCount} total  •  ${provider.publishedCount} published', style: Theme.of(context).textTheme.bodyMedium),
              ])),
              GradientButton(label: 'New Announcement', icon: Icons.add, onPressed: () => _showForm(context, auth, provider)),
            ]),
            const SizedBox(height: 20),
          ],
          // Search & filter
          Row(children: [
            Expanded(child: TextField(
              decoration: const InputDecoration(hintText: 'Search announcements...', prefixIcon: Icon(Icons.search, size: 20)),
              onChanged: provider.setSearchQuery,
            )),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: DropdownButtonFormField<String>(
              initialValue: provider.filterCategory,
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
              items: ['All', ...AppConstants.announcementCategories].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => provider.setFilterCategory(v ?? 'All'),
            )),
          ]),
          const SizedBox(height: 16),
          // List
          Expanded(
            child: provider.isLoading
                ? ShimmerLoading.list()
                : provider.announcements.isEmpty
                    ? EmptyState(icon: Icons.campaign_outlined, title: 'No Announcements', subtitle: 'Create your first announcement to get started.',
                        action: GradientButton(label: 'Create Announcement', onPressed: () => _showForm(context, auth, provider)))
                    : ListView.builder(
                        itemCount: provider.announcements.length,
                        itemBuilder: (_, i) {
                          final a = provider.announcements[i];
                          return AnnouncementCard(
                            announcement: a, isStaff: true,
                            onEdit: () => _showForm(context, auth, provider, announcement: a),
                            onDelete: () async {
                              final confirm = await ConfirmDialog.show(context, title: 'Delete Announcement', message: 'Are you sure you want to delete "${a.title}"?');
                              if (confirm == true) provider.deleteAnnouncement(a.id);
                            },
                            onTogglePublish: () => provider.togglePublish(a),
                            onTogglePin: () => provider.togglePin(a),
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }

  void _showForm(BuildContext context, AuthProvider auth, AnnouncementProvider provider, {dynamic announcement}) {
    showDialog(context: context, builder: (_) => AnnouncementForm(
      announcement: announcement,
      onSave: (a) {
        final withAuthor = a.copyWith(authorId: auth.currentUser?.uid ?? '', authorName: auth.currentUser?.displayName ?? 'Staff');
        if (announcement != null) { provider.updateAnnouncement(withAuthor); } else { provider.addAnnouncement(withAuthor); }
      },
    ));
  }
}
