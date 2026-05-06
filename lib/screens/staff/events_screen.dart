import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/cards/event_card.dart';
import '../../widgets/forms/event_form.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/responsive_builder.dart';

class StaffEventsScreen extends StatelessWidget {
  const StaffEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final auth = context.read<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('Events')) : null,
      floatingActionButton: isMobile ? FloatingActionButton(onPressed: () => _showForm(context, auth, provider), child: const Icon(Icons.add)) : null,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMobile) ...[
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Events', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 4),
                Text('${provider.totalCount} total  •  ${provider.upcomingCount} upcoming', style: Theme.of(context).textTheme.bodyMedium),
              ])),
              GradientButton(label: 'New Event', icon: Icons.add, onPressed: () => _showForm(context, auth, provider)),
            ]),
            const SizedBox(height: 20),
          ],
          Row(children: [
            Expanded(child: TextField(decoration: const InputDecoration(hintText: 'Search events...', prefixIcon: Icon(Icons.search, size: 20)), onChanged: provider.setSearchQuery)),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: DropdownButtonFormField<String>(
              initialValue: 'All',
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
              items: ['All', ...AppConstants.eventCategories].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => provider.setFilterCategory(v ?? 'All'),
            )),
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: provider.isLoading
                ? ShimmerLoading.list()
                : provider.events.isEmpty
                    ? EmptyState(icon: Icons.event_outlined, title: 'No Events', subtitle: 'Create your first event.', action: GradientButton(label: 'Create Event', onPressed: () => _showForm(context, auth, provider)))
                    : ListView.builder(
                        itemCount: provider.events.length,
                        itemBuilder: (_, i) {
                          final e = provider.events[i];
                          return EventCard(event: e, isStaff: true,
                            onEdit: () => _showForm(context, auth, provider, event: e),
                            onDelete: () async { final c = await ConfirmDialog.show(context, title: 'Delete Event', message: 'Delete "${e.title}"?'); if (c == true) provider.deleteEvent(e.id); },
                            onTogglePublish: () => provider.togglePublish(e),
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }

  void _showForm(BuildContext context, AuthProvider auth, EventProvider provider, {dynamic event}) {
    showDialog(context: context, builder: (_) => EventForm(event: event, onSave: (e) {
      final withAuthor = e.copyWith(authorId: auth.currentUser?.uid ?? '', authorName: auth.currentUser?.displayName ?? 'Staff');
      if (event != null) { provider.updateEvent(withAuthor); } else { provider.addEvent(withAuthor); }
    }));
  }
}
