import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/responsive_builder.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameC = TextEditingController();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameC.text = auth.currentUser?.displayName ?? '';
  }

  @override
  void dispose() { _nameC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('Settings')) : null,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isMobile) ...[
            Text('Settings', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 4),
            Text('Manage your profile', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 28),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(children: [
              // Profile card
              GlassCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 20),
                  Row(children: [
                    CircleAvatar(radius: 32, backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
                      child: Text(auth.currentUser?.displayName.isNotEmpty == true ? auth.currentUser!.displayName[0].toUpperCase() : 'S', style: const TextStyle(color: AppTheme.primary, fontSize: 24, fontWeight: FontWeight.w700))),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(auth.currentUser?.displayName ?? 'Staff', style: Theme.of(context).textTheme.headlineSmall),
                      Text(auth.currentUser?.email ?? '', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Builder(builder: (context) {
                        final isAdmin = auth.currentUser?.isAdmin ?? false;
                        final roleColor = isAdmin ? AppTheme.primary : AppTheme.info;
                        return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: roleColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(auth.currentUser?.role.toUpperCase() ?? 'STAFF', style: TextStyle(color: roleColor, fontSize: 11, fontWeight: FontWeight.w600)));
                      }),
                    ])),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              // Edit name
              GlassCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Display Name', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  TextField(controller: _nameC, decoration: const InputDecoration(labelText: 'Full Name'), enabled: _editing),
                  const SizedBox(height: 16),
                  _editing
                      ? Row(children: [
                          Expanded(child: OutlinedButton(onPressed: () { _nameC.text = auth.currentUser?.displayName ?? ''; setState(() => _editing = false); }, child: const Text('Cancel'))),
                          const SizedBox(width: 12),
                          Expanded(child: GradientButton(label: 'Save', isLoading: auth.isLoading, onPressed: () async {
                            final success = await auth.updateDisplayName(_nameC.text);
                            if (success) setState(() => _editing = false);
                          })),
                        ])
                      : OutlinedButton(onPressed: () => setState(() => _editing = true), child: const Text('Edit Name')),
                ]),
              ),
              const SizedBox(height: 16),
              // Account info
              GlassCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Account', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  _infoRow('Email', auth.currentUser?.email ?? ''),
                  _infoRow('Role', auth.currentUser?.role ?? 'staff'),
                  _infoRow('Member Since', auth.currentUser?.createdAt.toString().split(' ')[0] ?? ''),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
      Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyLarge)),
    ]),
  );
}
