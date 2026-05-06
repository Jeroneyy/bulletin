import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/advisory_provider.dart';
import '../../widgets/cards/advisory_card.dart';
import '../../widgets/forms/advisory_form.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/responsive_builder.dart';

class StaffAdvisoriesScreen extends StatelessWidget {
  const StaffAdvisoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdvisoryProvider>();
    final auth = context.read<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('Advisories')) : null,
      floatingActionButton: isMobile ? FloatingActionButton(onPressed: () => _showForm(context, auth, provider), child: const Icon(Icons.add)) : null,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMobile) ...[
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Advisories', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 4),
                Text('${provider.totalCount} total  •  ${provider.activeCount} active', style: Theme.of(context).textTheme.bodyMedium),
              ])),
              GradientButton(label: 'New Advisory', icon: Icons.add, onPressed: () => _showForm(context, auth, provider)),
            ]),
            const SizedBox(height: 20),
          ],
          Row(children: [
            Expanded(child: TextField(decoration: const InputDecoration(hintText: 'Search advisories...', prefixIcon: Icon(Icons.search, size: 20)), onChanged: provider.setSearchQuery)),
            const SizedBox(width: 12),
            SizedBox(width: 160, child: DropdownButtonFormField<String>(
              initialValue: 'All',
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14)),
              items: ['All', ...AppConstants.advisoryTypes].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => provider.setFilterType(v ?? 'All'),
            )),
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: provider.isLoading ? ShimmerLoading.list()
                : provider.advisories.isEmpty
                    ? EmptyState(icon: Icons.warning_amber_outlined, title: 'No Advisories', subtitle: 'Create your first advisory.', action: GradientButton(label: 'Create Advisory', onPressed: () => _showForm(context, auth, provider)))
                    : ListView.builder(
                        itemCount: provider.advisories.length,
                        itemBuilder: (_, i) {
                          final a = provider.advisories[i];
                          return AdvisoryCard(advisory: a, isStaff: true,
                            onEdit: () => _showForm(context, auth, provider, advisory: a),
                            onDelete: () async { final c = await ConfirmDialog.show(context, title: 'Delete Advisory', message: 'Delete "${a.title}"?'); if (c == true) provider.deleteAdvisory(a.id); },
                            onTogglePublish: () => provider.togglePublish(a),
                            onToggleActive: () => provider.toggleActive(a),
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }

  void _showForm(BuildContext context, AuthProvider auth, AdvisoryProvider provider, {dynamic advisory}) {
    showDialog(context: context, builder: (_) => AdvisoryForm(advisory: advisory, onSave: (a) {
      final withAuthor = a.copyWith(authorId: auth.currentUser?.uid ?? '', authorName: auth.currentUser?.displayName ?? 'Staff');
      if (advisory != null) { provider.updateAdvisory(withAuthor); } else { provider.addAdvisory(withAuthor); }
    }));
  }
}
