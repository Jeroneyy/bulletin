import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/advisory_provider.dart';
import '../../providers/job_provider.dart';
import '../../widgets/common/responsive_builder.dart';
import 'dashboard_screen.dart';
import 'announcements_screen.dart';
import 'events_screen.dart';
import 'advisories_screen.dart';
import 'jobs_screen.dart';
import 'settings_screen.dart';
import 'user_management_screen.dart';

class StaffShell extends StatefulWidget {
  final int initialIndex;
  const StaffShell({super.key, this.initialIndex = 0});
  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  late int _currentIndex;

  /// Build nav items dynamically based on role.
  List<_NavItem> _getNavItems(bool isAdmin) {
    final items = <_NavItem>[
      const _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
      const _NavItem(icon: Icons.campaign_outlined, activeIcon: Icons.campaign, label: 'Announcements'),
      const _NavItem(icon: Icons.event_outlined, activeIcon: Icons.event, label: 'Events'),
      const _NavItem(icon: Icons.warning_amber_outlined, activeIcon: Icons.warning_amber, label: 'Advisories'),
      const _NavItem(icon: Icons.work_outline, activeIcon: Icons.work, label: 'Jobs'),
    ];
    if (isAdmin) {
      items.add(const _NavItem(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Users'));
    }
    items.add(const _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'));
    return items;
  }

  /// Build pages list dynamically based on role.
  List<Widget> _getPages(bool isAdmin) {
    final pages = <Widget>[
      const DashboardScreen(),
      const StaffAnnouncementsScreen(),
      const StaffEventsScreen(),
      const StaffAdvisoriesScreen(),
      const StaffJobsScreen(),
    ];
    if (isAdmin) {
      pages.add(const UserManagementScreen());
    }
    pages.add(const SettingsScreen());
    return pages;
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    // Init all streams for staff
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnnouncementProvider>().initStream();
      context.read<EventProvider>().initStream();
      context.read<AdvisoryProvider>().initStream();
      context.read<JobProvider>().initStream();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isMobile = ResponsiveBuilder.isMobile(context);
    final isAdmin = auth.isAdmin;
    final navItems = _getNavItems(isAdmin);
    final pages = _getPages(isAdmin);

    // Clamp currentIndex to valid range
    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: isMobile ? _buildDrawer(auth, navItems) : null,
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(auth, navItems),
          Expanded(child: pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar: isMobile ? _buildBottomNav(navItems) : null,
    );
  }

  Widget _buildSidebar(AuthProvider auth, List<_NavItem> navItems) {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(10)),
              child: const Text('BB', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Barangay Bulletin', style: Theme.of(context).textTheme.titleMedium),
              Text(auth.isAdmin ? 'Admin Portal' : 'Staff Portal', style: Theme.of(context).textTheme.labelSmall),
            ])),
          ]),
        ),
        const Divider(height: 1),
        const SizedBox(height: 8),
        // Nav items
        ...List.generate(navItems.length, (i) => _buildNavTile(i, navItems)),
        const Spacer(),
        const Divider(height: 1),
        // User info
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 18, backgroundColor: (auth.isAdmin ? AppTheme.primary : AppTheme.info).withValues(alpha: 0.2),
              child: Text(auth.currentUser?.displayName.isNotEmpty == true ? auth.currentUser!.displayName[0].toUpperCase() : 'S', style: TextStyle(color: auth.isAdmin ? AppTheme.primary : AppTheme.info, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(auth.currentUser?.displayName ?? 'Staff', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: (auth.isAdmin ? AppTheme.primary : AppTheme.info).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    auth.currentUser?.role.toUpperCase() ?? 'STAFF',
                    style: TextStyle(
                      color: auth.isAdmin ? AppTheme.primary : AppTheme.info,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ]),
            ])),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(width: double.infinity, child: OutlinedButton.icon(
            onPressed: () async { await auth.signOut(); if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.home); },
            icon: const Icon(Icons.logout, size: 16), label: const Text('Sign Out'),
          )),
        ),
      ]),
    );
  }

  Widget _buildNavTile(int index, List<_NavItem> navItems) {
    final item = navItems[index];
    final isActive = _currentIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          onTap: () => setState(() => _currentIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.primary.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: isActive ? Border.all(color: AppTheme.primary.withValues(alpha: 0.2)) : null,
            ),
            child: Row(children: [
              Icon(isActive ? item.activeIcon : item.icon, size: 20, color: isActive ? AppTheme.primary : AppTheme.textSecondary),
              const SizedBox(width: 12),
              Text(item.label, style: TextStyle(color: isActive ? AppTheme.primary : AppTheme.textSecondary, fontWeight: isActive ? FontWeight.w600 : FontWeight.w400, fontSize: 14)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(AuthProvider auth, List<_NavItem> navItems) {
    return Drawer(
      backgroundColor: AppTheme.surface,
      child: SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(10)), child: const Text('BB', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Text(auth.isAdmin ? 'Admin Portal' : 'Staff Portal', style: Theme.of(context).textTheme.titleMedium),
          ]),
        ),
        const Divider(height: 1),
        ...List.generate(navItems.length, (i) {
          final item = navItems[i];
          final isActive = _currentIndex == i;
          return ListTile(
            leading: Icon(isActive ? item.activeIcon : item.icon, color: isActive ? AppTheme.primary : AppTheme.textSecondary),
            title: Text(item.label, style: TextStyle(color: isActive ? AppTheme.primary : AppTheme.textPrimary)),
            selected: isActive,
            onTap: () { setState(() => _currentIndex = i); Navigator.pop(context); },
          );
        }),
        const Spacer(),
        const Divider(height: 1),
        // Role badge in drawer
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: (auth.isAdmin ? AppTheme.primary : AppTheme.info).withValues(alpha: 0.2),
              child: Text(
                auth.currentUser?.displayName.isNotEmpty == true ? auth.currentUser!.displayName[0].toUpperCase() : 'S',
                style: TextStyle(color: auth.isAdmin ? AppTheme.primary : AppTheme.info, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(auth.currentUser?.displayName ?? 'Staff', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.textPrimary, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: (auth.isAdmin ? AppTheme.primary : AppTheme.info).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  auth.currentUser?.role.toUpperCase() ?? 'STAFF',
                  style: TextStyle(color: auth.isAdmin ? AppTheme.primary : AppTheme.info, fontSize: 9, fontWeight: FontWeight.w700),
                ),
              ),
            ])),
          ]),
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: AppTheme.tertiary),
          title: Text('Sign Out', style: TextStyle(color: AppTheme.tertiary)),
          onTap: () async { await auth.signOut(); if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.home); },
        ),
      ])),
    );
  }

  Widget _buildBottomNav(List<_NavItem> navItems) {
    // Bottom nav shows max 5 items; collapse extras under "More"
    final bottomItems = navItems.length <= 5
        ? navItems
        : navItems.take(5).toList();
    final clampedIndex = _currentIndex < bottomItems.length ? _currentIndex : 0;

    return Container(
      decoration: const BoxDecoration(color: AppTheme.surface, border: Border(top: BorderSide(color: AppTheme.border))),
      child: BottomNavigationBar(
        currentIndex: clampedIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        elevation: 0,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: bottomItems.map((item) => BottomNavigationBarItem(icon: Icon(item.icon), activeIcon: Icon(item.activeIcon), label: item.label)).toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}
