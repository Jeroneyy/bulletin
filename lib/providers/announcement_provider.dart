import 'dart:async';
import 'package:flutter/material.dart';
import '../models/announcement_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

/// Provider for managing announcements.
class AnnouncementProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<AnnouncementModel> _announcements = [];
  List<AnnouncementModel> _publishedAnnouncements = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterCategory = 'All';
  StreamSubscription? _subscription;
  StreamSubscription? _publicSubscription;

  List<AnnouncementModel> get announcements => _filteredAnnouncements;
  List<AnnouncementModel> get allAnnouncements => _announcements;
  List<AnnouncementModel> get publishedAnnouncements =>
      _filteredPublishedAnnouncements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get filterCategory => _filterCategory;

  int get totalCount => _announcements.length;
  int get publishedCount =>
      _announcements.where((a) => a.isPublished).length;
  int get pinnedCount => _announcements.where((a) => a.isPinned).length;

  List<AnnouncementModel> get _filteredAnnouncements {
    var list = _announcements;
    if (_filterCategory != 'All') {
      list = list.where((a) => a.category == _filterCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      list = list
          .where((a) =>
              a.title.toLowerCase().contains(query) ||
              a.content.toLowerCase().contains(query))
          .toList();
    }
    return list;
  }

  List<AnnouncementModel> get _filteredPublishedAnnouncements {
    var list = _publishedAnnouncements;
    if (_filterCategory != 'All') {
      list = list.where((a) => a.category == _filterCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      list = list
          .where((a) =>
              a.title.toLowerCase().contains(query) ||
              a.content.toLowerCase().contains(query))
          .toList();
    }
    // Pinned items first
    list.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  /// Initialize real-time stream for staff (all announcements).
  void initStream() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService
        .getStream(AppConstants.announcementsCollection)
        .listen((snapshot) {
      _announcements = snapshot.docs
          .map((doc) => AnnouncementModel.fromMap(doc.data(), doc.id))
          .toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _errorMessage = 'Failed to load announcements.';
      _isLoading = false;
      notifyListeners();
    });
  }

  /// Initialize real-time stream for public (published only).
  void initPublicStream() {
    _publicSubscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _publicSubscription = _firestoreService
        .getPublishedStream(AppConstants.announcementsCollection)
        .listen((snapshot) {
      _publishedAnnouncements = snapshot.docs
          .map((doc) => AnnouncementModel.fromMap(doc.data(), doc.id))
          .toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _errorMessage = 'Failed to load announcements.';
      _isLoading = false;
      notifyListeners();
    });
  }

  /// Add a new announcement.
  Future<bool> addAnnouncement(AnnouncementModel announcement) async {
    try {
      await _firestoreService.addDocument(
        AppConstants.announcementsCollection,
        announcement.toMap(),
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create announcement.';
      notifyListeners();
      return false;
    }
  }

  /// Update an existing announcement.
  Future<bool> updateAnnouncement(AnnouncementModel announcement) async {
    try {
      await _firestoreService.updateDocument(
        AppConstants.announcementsCollection,
        announcement.id,
        announcement.copyWith(updatedAt: DateTime.now()).toMap(),
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update announcement.';
      notifyListeners();
      return false;
    }
  }

  /// Delete an announcement.
  Future<bool> deleteAnnouncement(String id) async {
    try {
      await _firestoreService.deleteDocument(
        AppConstants.announcementsCollection,
        id,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete announcement.';
      notifyListeners();
      return false;
    }
  }

  /// Toggle publish status.
  Future<bool> togglePublish(AnnouncementModel announcement) async {
    try {
      await _firestoreService.updateDocument(
        AppConstants.announcementsCollection,
        announcement.id,
        {
          'isPublished': !announcement.isPublished,
          'updatedAt': DateTime.now(),
        },
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update publish status.';
      notifyListeners();
      return false;
    }
  }

  /// Toggle pin status.
  Future<bool> togglePin(AnnouncementModel announcement) async {
    try {
      await _firestoreService.updateDocument(
        AppConstants.announcementsCollection,
        announcement.id,
        {
          'isPinned': !announcement.isPinned,
          'updatedAt': DateTime.now(),
        },
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update pin status.';
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterCategory(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _publicSubscription?.cancel();
    super.dispose();
  }
}
