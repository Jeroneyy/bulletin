import 'dart:async';
import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

/// Provider for managing events.
class EventProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<EventModel> _events = [];
  List<EventModel> _publishedEvents = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterCategory = 'All';
  StreamSubscription? _subscription;
  StreamSubscription? _publicSubscription;

  List<EventModel> get events => _filteredEvents;
  List<EventModel> get allEvents => _events;
  List<EventModel> get publishedEvents => _filteredPublishedEvents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalCount => _events.length;
  int get upcomingCount => _events.where((e) => e.isUpcoming).length;

  List<EventModel> get _filteredEvents {
    var list = _events;
    if (_filterCategory != 'All') {
      list = list.where((e) => e.category == _filterCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      list = list
          .where((e) =>
              e.title.toLowerCase().contains(query) ||
              e.description.toLowerCase().contains(query) ||
              e.location.toLowerCase().contains(query))
          .toList();
    }
    return list;
  }

  List<EventModel> get _filteredPublishedEvents {
    var list = _publishedEvents;
    if (_filterCategory != 'All') {
      list = list.where((e) => e.category == _filterCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      list = list
          .where((e) =>
              e.title.toLowerCase().contains(query) ||
              e.description.toLowerCase().contains(query))
          .toList();
    }
    // Sort upcoming first, then by event date
    list.sort((a, b) => a.eventDate.compareTo(b.eventDate));
    return list;
  }

  void initStream() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService
        .getStream(AppConstants.eventsCollection)
        .listen((snapshot) {
      _events = snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data(), doc.id))
          .toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _errorMessage = 'Failed to load events.';
      _isLoading = false;
      notifyListeners();
    });
  }

  void initPublicStream() {
    _publicSubscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _publicSubscription = _firestoreService
        .getPublishedStream(AppConstants.eventsCollection)
        .listen((snapshot) {
      _publishedEvents = snapshot.docs
          .map((doc) => EventModel.fromMap(doc.data(), doc.id))
          .toList();
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _errorMessage = 'Failed to load events.';
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> addEvent(EventModel event) async {
    try {
      await _firestoreService.addDocument(
        AppConstants.eventsCollection,
        event.toMap(),
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create event.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEvent(EventModel event) async {
    try {
      await _firestoreService.updateDocument(
        AppConstants.eventsCollection,
        event.id,
        event.copyWith(updatedAt: DateTime.now()).toMap(),
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update event.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEvent(String id) async {
    try {
      await _firestoreService.deleteDocument(
        AppConstants.eventsCollection,
        id,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete event.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> togglePublish(EventModel event) async {
    try {
      await _firestoreService.updateDocument(
        AppConstants.eventsCollection,
        event.id,
        {'isPublished': !event.isPublished, 'updatedAt': DateTime.now()},
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update publish status.';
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
