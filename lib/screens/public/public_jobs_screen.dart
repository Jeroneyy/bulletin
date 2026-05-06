import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/job_provider.dart';
import '../../widgets/cards/job_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/responsive_builder.dart';

class PublicJobsScreen extends StatelessWidget {
  const PublicJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Job Opportunities', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 4),
            Text('Find local job opportunities in your barangay', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: isMobile ? double.infinity : 300,
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search jobs...', prefixIcon: Icon(Icons.search, size: 20)),
                  onChanged: provider.setSearchQuery,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: DropdownButtonFormField<String>(
                  initialValue: 'All',
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
                  items: ['All', ...AppConstants.jobTypes].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => provider.setFilterType(v ?? 'All'),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            if (provider.isLoading)
              ShimmerLoading.list(count: 4)
            else if (provider.publishedJobs.isEmpty)
              const EmptyState(icon: Icons.work_outline, title: 'No Jobs', subtitle: 'Check back later for job opportunities.')
            else
              ...provider.publishedJobs.map((j) => JobCard(job: j)),
          ]),
        ),
      ),
    );
  }
}
