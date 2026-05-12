import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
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
  bool _photoUploading = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameC.text = auth.currentUser?.displayName ?? '';
  }

  @override
  void dispose() { _nameC.dispose(); super.dispose(); }

  final StorageService _storageService = StorageService();

  Future<void> _pickAndUploadPhoto(AuthProvider auth) async {
    final base64 = await _storageService.pickAndEncodeImage();
    if (base64 == null) return;

    setState(() => _photoUploading = true);
    final success = await auth.updateProfilePhoto(base64);
    setState(() => _photoUploading = false);

    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated!'), backgroundColor: AppTheme.secondary),
      );
    } else if (mounted && auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!), backgroundColor: AppTheme.tertiary),
      );
    }
  }

  Future<void> _removePhoto(AuthProvider auth) async {
    setState(() => _photoUploading = true);
    final success = await auth.removeProfilePhoto();
    setState(() => _photoUploading = false);

    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo removed.'), backgroundColor: AppTheme.secondary),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);
    final user = auth.currentUser;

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
              // Profile Photo Card
              GlassCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Profile Photo', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 20),
                  Center(
                    child: Column(children: [
                      Stack(
                        children: [
                          _buildAvatar(user, 52),
                          if (_photoUploading)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.black.withValues(alpha: 0.5),
                                ),
                                child: const Center(
                                  child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                                ),
                              ),
                            ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: GestureDetector(
                              onTap: _photoUploading ? null : () => _pickAndUploadPhoto(auth),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppTheme.surface, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _photoUploading ? null : () => _pickAndUploadPhoto(auth),
                            icon: const Icon(Icons.upload, size: 16),
                            label: const Text('Upload Photo'),
                          ),
                          if (user?.hasPhoto == true) ...[
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: _photoUploading ? null : () => _removePhoto(auth),
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Remove'),
                              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.tertiary),
                            ),
                          ],
                        ],
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              // Profile info card
              GlassCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 20),
                  Row(children: [
                    _buildAvatar(user, 32),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(user?.displayName ?? 'Staff', style: Theme.of(context).textTheme.headlineSmall),
                      Text(user?.email ?? '', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Builder(builder: (context) {
                        final isAdmin = user?.isAdmin ?? false;
                        final roleColor = isAdmin ? AppTheme.primary : AppTheme.info;
                        return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: roleColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                          child: Text(user?.role.toUpperCase() ?? 'STAFF', style: TextStyle(color: roleColor, fontSize: 11, fontWeight: FontWeight.w600)));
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
                          Expanded(child: OutlinedButton(onPressed: () { _nameC.text = user?.displayName ?? ''; setState(() => _editing = false); }, child: const Text('Cancel'))),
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
                  _infoRow('Email', user?.email ?? ''),
                  _infoRow('Role', user?.role ?? 'staff'),
                  _infoRow('Member Since', user?.createdAt.toString().split(' ')[0] ?? ''),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildAvatar(dynamic user, double radius) {
    if (user != null && user.hasPhoto) {
      try {
        final bytes = base64Decode(user.photoBase64!.contains(',')
            ? user.photoBase64!.split(',').last
            : user.photoBase64!);
        return CircleAvatar(
          radius: radius,
          backgroundImage: MemoryImage(bytes),
          backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
        );
      } catch (_) {}
    }
    final isAdmin = user?.isAdmin ?? false;
    final color = isAdmin ? AppTheme.primary : AppTheme.info;
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.2),
      child: Text(
        user?.displayName?.isNotEmpty == true ? user!.displayName[0].toUpperCase() : 'S',
        style: TextStyle(color: color, fontSize: radius * 0.7, fontWeight: FontWeight.w700),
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
