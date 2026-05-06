import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/event_provider.dart';
import '../../widgets/cards/event_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/responsive_builder.dart';

class PublicEventsScreen extends StatelessWidget {
  const PublicEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Events', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 4),
            Text('Upcoming community events and activities', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search events...', prefixIcon: Icon(Icons.search, size: 20)),
                  onChanged: provider.setSearchQuery,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: DropdownButtonFormField<String>(
                  initialValue: 'All',
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
                  items: ['All', ...AppConstants.eventCategories].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => provider.setFilterCategory(v ?? 'All'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            if (provider.isLoading)
              ShimmerLoading.list(count: 4)
            else if (provider.publishedEvents.isEmpty)
              const EmptyState(icon: Icons.event_outlined, title: 'No Events', subtitle: 'Check back later for upcoming community events.')
            else
              ...provider.publishedEvents.map((e) => EventCard(event: e)),
          ]),
        ),
      ),
    );
  }
}
