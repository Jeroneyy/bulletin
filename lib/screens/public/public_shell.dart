import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../config/app_routes.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/event_provider.dart';
import '../../providers/advisory_provider.dart';
import '../../providers/job_provider.dart';
import '../../widgets/common/responsive_builder.dart';
import 'bulletin_home_screen.dart';
import 'public_announcements_screen.dart';
import 'public_events_screen.dart';
import 'public_advisories_screen.dart';
import 'public_jobs_screen.dart';

class PublicShell extends StatefulWidget {
  final int initialTab;
  const PublicShell({super.key, this.initialTab = 0});
  @override
  State<PublicShell> createState() => _PublicShellState();
}

class _PublicShellState extends State<PublicShell> {
  late int _currentTab;
  final _tabs = const ['Home', 'Announcements', 'Events', 'Advisories', 'Jobs'];

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnnouncementProvider>().initPublicStream();
      context.read<EventProvider>().initPublicStream();
      context.read<AdvisoryProvider>().initPublicStream();
      context.read<JobProvider>().initPublicStream();
    });
  }

  Widget _buildPage() {
    switch (_currentTab) {
      case 0: return BulletinHomeScreen(onNavigate: (i) => setState(() => _currentTab = i));
      case 1: return const PublicAnnouncementsScreen();
      case 2: return const PublicEventsScreen();
      case 3: return const PublicAdvisoriesScreen();
      case 4: return const PublicJobsScreen();
      default: return BulletinHomeScreen(onNavigate: (i) => setState(() => _currentTab = i));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBuilder.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(isMobile),
      drawer: isMobile ? _buildDrawer() : null,
      body: _buildPage(),
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  PreferredSizeWidget _buildAppBar(bool isMobile) {
    return AppBar(
      backgroundColor: AppTheme.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      leading: isMobile ? null : Padding(
        padding: const EdgeInsets.only(left: 20),
        child: Center(child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(8)),
          child: const Text('BB', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
        )),
      ),
      title: isMobile
          ? Row(children: [
              Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(6)),
                child: const Text('BB', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800))),
              const SizedBox(width: 10),
              const Text('Barangay Bulletin'),
            ])
          : Row(
              children: [
                const SizedBox(width: 8),
                Text('Barangay Bulletin', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(width: 40),
                // Desktop nav tabs
                ...List.generate(_tabs.length, (i) => _navTab(i)),
              ],
            ),
      actions: [
        // Subtle, small login icon button — minimal footprint
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Tooltip(
            message: 'Login',
            child: IconButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              icon: Icon(
                Icons.admin_panel_settings_outlined,
                size: 20,
                color: AppTheme.textSecondary.withValues(alpha: 0.45),
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: const EdgeInsets.all(8),
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppTheme.border)),
    );
  }

  Widget _navTab(int index) {
    final isActive = _currentTab == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: TextButton(
        onPressed: () => setState(() => _currentTab = index),
        style: TextButton.styleFrom(
          foregroundColor: isActive ? AppTheme.primary : AppTheme.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          backgroundColor: isActive ? AppTheme.primary.withValues(alpha: 0.08) : Colors.transparent,
        ),
        child: Text(_tabs[index], style: TextStyle(fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppTheme.surface,
      child: SafeArea(child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(10)),
              child: const Text('BB', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Text('Barangay Bulletin', style: Theme.of(context).textTheme.titleMedium),
          ]),
        ),
        const Divider(height: 1),
        ...List.generate(_tabs.length, (i) => ListTile(
          leading: Icon(_tabIcon(i), color: _currentTab == i ? AppTheme.primary : AppTheme.textSecondary),
          title: Text(_tabs[i]), selected: _currentTab == i,
          onTap: () { setState(() => _currentTab = i); Navigator.pop(context); },
        )),
        const Spacer(),
        // Subtle login in drawer — at the very bottom, muted style
        const Divider(height: 1),
        ListTile(
          leading: Icon(Icons.admin_panel_settings_outlined, color: AppTheme.textSecondary.withValues(alpha: 0.5), size: 20),
          title: Text('Login', style: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.5), fontSize: 13)),
          dense: true,
          onTap: () => Navigator.pushNamed(context, AppRoutes.login),
        ),
      ])),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(color: AppTheme.surface, border: Border(top: BorderSide(color: AppTheme.border))),
      child: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        elevation: 0, selectedFontSize: 11, unselectedFontSize: 11,
        items: List.generate(_tabs.length, (i) => BottomNavigationBarItem(icon: Icon(_tabIcon(i)), label: _tabs[i])),
      ),
    );
  }

  IconData _tabIcon(int i) {
    switch (i) {
      case 0: return Icons.home_outlined;
      case 1: return Icons.campaign_outlined;
      case 2: return Icons.event_outlined;
      case 3: return Icons.warning_amber_outlined;
      case 4: return Icons.work_outline;
      default: return Icons.home_outlined;
    }
  }
}
