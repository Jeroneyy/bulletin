import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/advisory_provider.dart';
import '../../widgets/cards/advisory_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/responsive_builder.dart';

class PublicAdvisoriesScreen extends StatelessWidget {
  const PublicAdvisoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdvisoryProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Advisories', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 4),
            Text('Public advisories and important notices', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search advisories...', prefixIcon: Icon(Icons.search, size: 20)),
                  onChanged: provider.setSearchQuery,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: DropdownButtonFormField<String>(
                  initialValue: 'All',
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
                  items: ['All', ...AppConstants.advisoryTypes].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => provider.setFilterType(v ?? 'All'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            if (provider.isLoading)
              ShimmerLoading.list(count: 4)
            else if (provider.publishedAdvisories.isEmpty)
              const EmptyState(icon: Icons.warning_amber_outlined, title: 'No Advisories', subtitle: 'No current public advisories.')
            else
              ...provider.publishedAdvisories.map((a) => AdvisoryCard(advisory: a)),
          ]),
        ),
      ),
    );
  }
}
