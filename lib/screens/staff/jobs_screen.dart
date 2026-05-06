import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/job_provider.dart';
import '../../widgets/cards/job_card.dart';
import '../../widgets/forms/job_form.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/responsive_builder.dart';

class StaffJobsScreen extends StatelessWidget {
  const StaffJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JobProvider>();
    final auth = context.read<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('Job Postings')) : null,
      floatingActionButton: isMobile ? FloatingActionButton(onPressed: () => _showForm(context, auth, provider), child: const Icon(Icons.add)) : null,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMobile) ...[
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Job Postings', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 4),
                Text('${provider.totalCount} total  •  ${provider.activeCount} active', style: Theme.of(context).textTheme.bodyMedium),
              ])),
              GradientButton(label: 'New Job', icon: Icons.add, onPressed: () => _showForm(context, auth, provider)),
            ]),
            const SizedBox(height: 20),
          ],
          Row(children: [
            Expanded(child: TextField(decoration: const InputDecoration(hintText: 'Search jobs...', prefixIcon: Icon(Icons.search, size: 20)), onChanged: provider.setSearchQuery)),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: DropdownButtonFormField<String>(
              initialValue: 'All',
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
              items: ['All', ...AppConstants.jobTypes].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => provider.setFilterType(v ?? 'All'),
            )),
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: provider.isLoading ? ShimmerLoading.list()
                : provider.jobs.isEmpty
                    ? EmptyState(icon: Icons.work_outline, title: 'No Jobs', subtitle: 'Post your first job opportunity.', action: GradientButton(label: 'Create Job', onPressed: () => _showForm(context, auth, provider)))
                    : ListView.builder(
                        itemCount: provider.jobs.length,
                        itemBuilder: (_, i) {
                          final j = provider.jobs[i];
                          return JobCard(job: j, isStaff: true,
                            onEdit: () => _showForm(context, auth, provider, job: j),
                            onDelete: () async { final c = await ConfirmDialog.show(context, title: 'Delete Job', message: 'Delete "${j.title}"?'); if (c == true) provider.deleteJob(j.id); },
                            onTogglePublish: () => provider.togglePublish(j),
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }

  void _showForm(BuildContext context, AuthProvider auth, JobProvider provider, {dynamic job}) {
    showDialog(context: context, builder: (_) => JobForm(job: job, onSave: (j) {
      final withAuthor = j.copyWith(authorId: auth.currentUser?.uid ?? '', authorName: auth.currentUser?.displayName ?? 'Staff');
      if (job != null) { provider.updateJob(withAuthor); } else { provider.addJob(withAuthor); }
    }));
  }
}
