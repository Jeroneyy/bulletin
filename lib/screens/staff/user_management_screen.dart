import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../widgets/common/glass_card.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/responsive_builder.dart';
import '../../widgets/common/confirm_dialog.dart';

/// Admin-only screen for managing users: approve pending registrations,
/// add new staff, and change roles.
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().initUsersStream();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: isMobile ? AppBar(title: const Text('User Management')) : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMobile)
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('User Management',
                      style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(height: 4),
                  Text('Manage staff accounts and pending registrations',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 20),
                ],
              ),
            ),

          // Stat summary
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _statChip(
                  'Pending',
                  '${auth.pendingUsers.length}',
                  AppTheme.amber,
                  Icons.hourglass_top,
                ),
                _statChip(
                  'Approved Staff',
                  '${auth.approvedStaff.length}',
                  AppTheme.secondary,
                  Icons.verified,
                ),
                _statChip(
                  'Total Users',
                  '${auth.allUsers.length}',
                  AppTheme.info,
                  Icons.people,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tab bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppTheme.border),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppTheme.primary,
                unselectedLabelColor: AppTheme.textSecondary,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerHeight: 0,
                indicator: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                      color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.hourglass_top, size: 16),
                        const SizedBox(width: 6),
                        const Text('Pending'),
                        if (auth.pendingUsers.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.amber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${auth.pendingUsers.length}',
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 16),
                        SizedBox(width: 6),
                        Text('All Users'),
                      ],
                    ),
                  ),
                  const Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_outlined, size: 16),
                        SizedBox(width: 6),
                        Text('Add Staff'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Tab views
          Expanded(
            child: auth.usersLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPendingTab(auth, isMobile),
                      _buildAllUsersTab(auth, isMobile),
                      _buildAddStaffTab(auth, isMobile),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(value,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color.withValues(alpha: 0.8), fontSize: 13)),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  //  Pending Approvals Tab
  // ──────────────────────────────────────────────

  Widget _buildPendingTab(AuthProvider auth, bool isMobile) {
    if (auth.pendingUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline,
                size: 64,
                color: AppTheme.secondary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text('No Pending Registrations',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('All registration requests have been processed',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28),
      itemCount: auth.pendingUsers.length,
      itemBuilder: (context, index) {
        final user = auth.pendingUsers[index];
        return _PendingUserCard(
          user: user,
          onApprove: () => _approveUser(auth, user),
          onReject: () => _rejectUser(auth, user),
        );
      },
    );
  }

  Future<void> _approveUser(AuthProvider auth, UserModel user) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Approve Registration',
      message:
          'Approve ${user.displayName} (${user.email}) as staff? They will be able to log in and manage content.',
      confirmLabel: 'Approve',
      confirmColor: AppTheme.secondary,
    );
    if (confirmed == true) {
      final success = await auth.approveUser(user.uid);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${user.displayName} has been approved.'),
              backgroundColor: AppTheme.secondary),
        );
      }
    }
  }

  Future<void> _rejectUser(AuthProvider auth, UserModel user) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Reject Registration',
      message:
          'Reject ${user.displayName} (${user.email})? This will remove their registration request.',
      confirmLabel: 'Reject',
      confirmColor: AppTheme.tertiary,
    );
    if (confirmed == true) {
      final success = await auth.rejectUser(user.uid);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${user.displayName}\'s request has been rejected.'),
              backgroundColor: AppTheme.tertiary),
        );
      }
    }
  }

  // ──────────────────────────────────────────────
  //  All Users Tab
  // ──────────────────────────────────────────────

  Widget _buildAllUsersTab(AuthProvider auth, bool isMobile) {
    final approvedUsers =
        auth.allUsers.where((u) => u.isApproved || u.isAdmin).toList();

    if (approvedUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline,
                size: 64,
                color: AppTheme.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text('No Users Yet',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('Add staff accounts from the "Add Staff" tab',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28),
      itemCount: approvedUsers.length,
      itemBuilder: (context, index) {
        final user = approvedUsers[index];
        final isCurrentUser = user.uid == auth.currentUser?.uid;
        return _UserCard(
          user: user,
          isCurrentUser: isCurrentUser,
          onChangeRole: isCurrentUser
              ? null
              : () => _showRoleDialog(auth, user),
          onEditInfo: isCurrentUser
              ? null
              : () => _showEditInfoDialog(auth, user),
          onDelete: isCurrentUser
              ? null
              : () => _deleteUser(auth, user),
        );
      },
    );
  }

  Future<void> _showRoleDialog(AuthProvider auth, UserModel user) async {
    final newRole = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Role'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Change role for ${user.displayName}',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.person, color: AppTheme.info),
              title: const Text('Staff'),
              subtitle: const Text('Can manage content'),
              selected: user.role == 'staff',
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              selectedTileColor: AppTheme.info.withValues(alpha: 0.1),
              onTap: () => Navigator.pop(ctx, 'staff'),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings,
                  color: AppTheme.primary),
              title: const Text('Admin'),
              subtitle: const Text('Full access + user management'),
              selected: user.role == 'admin',
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              selectedTileColor: AppTheme.primary.withValues(alpha: 0.1),
              onTap: () => Navigator.pop(ctx, 'admin'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
        ],
      ),
    );

    if (newRole != null && newRole != user.role) {
      final success = await auth.changeUserRole(user.uid, newRole);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${user.displayName} is now ${newRole == 'admin' ? 'an Admin' : 'Staff'}.'),
          ),
        );
      }
    }
  }

  Future<void> _deleteUser(AuthProvider auth, UserModel user) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete User',
      message:
          'Are you sure you want to delete ${user.displayName} (${user.email})? This action cannot be undone.',
      confirmLabel: 'Delete',
      confirmColor: AppTheme.tertiary,
    );
    if (confirmed == true) {
      final success = await auth.deleteUser(user.uid);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${user.displayName} has been deleted.'),
              backgroundColor: AppTheme.tertiary),
        );
      } else if (mounted && auth.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(auth.errorMessage!),
              backgroundColor: AppTheme.tertiary),
        );
      }
    }
  }

  // ──────────────────────────────────────────────
  //  Edit Staff Info Dialog
  // ──────────────────────────────────────────────

  Future<void> _showEditInfoDialog(AuthProvider auth, UserModel user) async {
    final nameC = TextEditingController(text: user.displayName);
    final emailC = TextEditingController(text: user.email);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.edit, color: AppTheme.info, size: 18),
          ),
          const SizedBox(width: 12),
          const Text('Edit Staff Info'),
        ]),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline, size: 20),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: emailC,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline, size: 20),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      final success = await auth.updateUserInfo(
        user.uid,
        displayName: nameC.text,
        email: emailC.text,
      );
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Staff info updated successfully.'),
            backgroundColor: AppTheme.secondary,
          ),
        );
      } else if (mounted && auth.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.errorMessage!),
            backgroundColor: AppTheme.tertiary,
          ),
        );
      }
    }

    nameC.dispose();
    emailC.dispose();
  }

  // ──────────────────────────────────────────────
  //  Add Staff Tab
  // ──────────────────────────────────────────────

  Widget _buildAddStaffTab(AuthProvider auth, bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: _AddStaffForm(auth: auth),
      ),
    );
  }
}

// ─────────────────────────────────────────────────
//  Shared avatar builder with photo support
// ─────────────────────────────────────────────────

Widget _buildUserAvatar(UserModel user, double radius, Color fallbackColor) {
  if (user.hasPhoto) {
    try {
      final photoData = user.photoBase64!;
      final bytes = base64Decode(
        photoData.contains(',') ? photoData.split(',').last : photoData,
      );
      return CircleAvatar(
        radius: radius,
        backgroundImage: MemoryImage(bytes),
        backgroundColor: fallbackColor.withValues(alpha: 0.15),
      );
    } catch (_) {}
  }
  return CircleAvatar(
    radius: radius,
    backgroundColor: fallbackColor.withValues(alpha: 0.15),
    child: Text(
      user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : '?',
      style: TextStyle(
        color: fallbackColor,
        fontWeight: FontWeight.w700,
        fontSize: radius * 0.75,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────
//  Pending User Card
// ─────────────────────────────────────────────────

class _PendingUserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingUserCard({
    required this.user,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Row(
          children: [
            // Avatar
            _buildUserAvatar(user, 24, AppTheme.amber),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.displayName,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(user.email,
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 12, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        'Registered ${DateFormat('MMM dd, yyyy').format(user.createdAt)}',
                        style: const TextStyle(
                            fontSize: 11, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onReject,
                  icon: const Icon(Icons.close, color: AppTheme.tertiary),
                  tooltip: 'Reject',
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.tertiary.withValues(alpha: 0.1),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check, color: AppTheme.secondary),
                  tooltip: 'Approve',
                  style: IconButton.styleFrom(
                    backgroundColor:
                        AppTheme.secondary.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────
//  Approved User Card
// ─────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  final UserModel user;
  final bool isCurrentUser;
  final VoidCallback? onChangeRole;
  final VoidCallback? onEditInfo;
  final VoidCallback? onDelete;

  const _UserCard({
    required this.user,
    required this.isCurrentUser,
    this.onChangeRole,
    this.onEditInfo,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final roleColor = user.isAdmin ? AppTheme.primary : AppTheme.info;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        child: Column(
          children: [
            Row(
              children: [
                _buildUserAvatar(user, 22, roleColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.displayName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppTheme.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.secondary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('You',
                                  style: TextStyle(
                                      color: AppTheme.secondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(user.email,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                // Role badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: roleColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        user.isAdmin
                            ? Icons.admin_panel_settings
                            : Icons.person,
                        size: 14,
                        color: roleColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        user.role.toUpperCase(),
                        style: TextStyle(
                            color: roleColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Action buttons row
            if (onChangeRole != null || onEditInfo != null || onDelete != null) ...[
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onEditInfo != null)
                    TextButton.icon(
                      onPressed: onEditInfo,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Info', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.info,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                    ),
                  if (onChangeRole != null) ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: onChangeRole,
                      icon: const Icon(Icons.swap_horiz, size: 16),
                      label: const Text('Change Role', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                    ),
                  ],
                  if (onDelete != null) ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text('Delete', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.tertiary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────
//  Add Staff Form
// ─────────────────────────────────────────────────

class _AddStaffForm extends StatefulWidget {
  final AuthProvider auth;
  const _AddStaffForm({required this.auth});

  @override
  State<_AddStaffForm> createState() => _AddStaffFormState();
}

class _AddStaffFormState extends State<_AddStaffForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obscure = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.person_add,
                      color: AppTheme.secondary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Add New Staff',
                          style:
                              Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 2),
                      Text(
                          'Create a pre-approved staff account',
                          style:
                              Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameC,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailC,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline, size: 20),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
                  v == null || !v.contains('@') ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passC,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              obscureText: _obscure,
              validator: (v) => v == null || v.length < 6
                  ? 'Min 6 characters'
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Create Staff Account',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    widget.auth.clearError();
    final success = await widget.auth.createStaffAccount(
      _emailC.text,
      _passC.text,
      _nameC.text,
    );

    setState(() => _isSubmitting = false);

    if (success && mounted) {
      _nameC.clear();
      _emailC.clear();
      _passC.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Staff account created successfully!'),
          backgroundColor: AppTheme.secondary,
        ),
      );
    } else if (mounted && widget.auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.auth.errorMessage!),
          backgroundColor: AppTheme.tertiary,
        ),
      );
    }
  }
}
