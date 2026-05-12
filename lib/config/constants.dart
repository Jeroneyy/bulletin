/// App-wide constants for the Barangay Bulletin system.
library;

class AppConstants {
  AppConstants._();

  // ── Responsive Breakpoints ──
  static const double mobileBreakpoint = 768;
  static const double tabletBreakpoint = 1200;

  // ── Announcement Categories ──
  static const List<String> announcementCategories = [
    'General',
    'Health',
    'Safety',
    'Education',
    'Infrastructure',
  ];

  // ── Announcement Priorities ──
  static const List<String> announcementPriorities = [
    'normal',
    'important',
    'urgent',
  ];

  // ── Event Categories ──
  static const List<String> eventCategories = [
    'Community',
    'Sports',
    'Health',
    'Education',
    'Cultural',
    'Government',
  ];

  // ── Advisory Types ──
  static const List<String> advisoryTypes = [
    'Weather',
    'Health',
    'Safety',
    'Traffic',
    'Utility',
    'General',
  ];

  // ── Advisory Severity Levels ──
  static const List<String> advisorySeverities = [
    'low',
    'medium',
    'high',
    'critical',
  ];

  // ── Job Types ──
  static const List<String> jobTypes = [
    'Full-time',
    'Part-time',
    'Contract',
    'Freelance',
  ];

  // ── Event Attendee Groups (presets for quick selection) ──
  static const List<String> eventAttendeeGroups = [
    'All Residents',
    'Barangay Officials',
    'Barangay Council',
    'SK Officials',
    'Senior Citizens',
    'Youth',
    'Women',
    'PWDs',
    'Health Workers',
    'Tanods',
    'Parents',
    'Business Owners',
  ];

  // ── Firestore Collection Names ──
  static const String usersCollection = 'users';
  static const String announcementsCollection = 'announcements';
  static const String eventsCollection = 'events';
  static const String advisoriesCollection = 'advisories';
  static const String jobsCollection = 'jobs';
}
