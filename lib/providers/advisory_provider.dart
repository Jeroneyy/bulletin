import 'dart:async';
import 'package:flutter/material.dart';
import '../models/advisory_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

class AdvisoryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<AdvisoryModel> _advisories = [];
  List<AdvisoryModel> _publishedAdvisories = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterType = 'All';
  StreamSubscription? _sub;
  StreamSubscription? _pubSub;

  List<AdvisoryModel> get advisories => _filtered;
  List<AdvisoryModel> get allAdvisories => _advisories;
  List<AdvisoryModel> get publishedAdvisories => _filteredPublished;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalCount => _advisories.length;
  int get activeCount => _advisories.where((a) => a.isActive && !a.isExpired).length;

  List<AdvisoryModel> get _filtered {
    var list = _advisories;
    if (_filterType != 'All') list = list.where((a) => a.type == _filterType).toList();
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((a) => a.title.toLowerCase().contains(q) || a.content.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  List<AdvisoryModel> get _filteredPublished {
    var list = _publishedAdvisories;
    if (_filterType != 'All') list = list.where((a) => a.type == _filterType).toList();
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((a) => a.title.toLowerCase().contains(q) || a.content.toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) {
      if (a.isActive && !b.isActive) return -1;
      if (!a.isActive && b.isActive) return 1;
      final sev = {'critical': 0, 'high': 1, 'medium': 2, 'low': 3};
      return (sev[a.severity] ?? 3).compareTo(sev[b.severity] ?? 3);
    });
    return list;
  }

  void initStream() {
    _sub?.cancel();
    _isLoading = true;
    notifyListeners();
    _sub = _firestoreService.getStream(AppConstants.advisoriesCollection).listen((snap) {
      _advisories = snap.docs.map((d) => AdvisoryModel.fromMap(d.data(), d.id)).toList();
      _isLoading = false;
      notifyListeners();
    });
  }

  void initPublicStream() {
    _pubSub?.cancel();
    _isLoading = true;
    notifyListeners();
    _pubSub = _firestoreService.getPublishedStream(AppConstants.advisoriesCollection).listen((snap) {
      _publishedAdvisories = snap.docs.map((d) => AdvisoryModel.fromMap(d.data(), d.id)).toList();
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> addAdvisory(AdvisoryModel a) async {
    try { await _firestoreService.addDocument(AppConstants.advisoriesCollection, a.toMap()); return true; }
    catch (e) { _errorMessage = 'Failed to create advisory.'; notifyListeners(); return false; }
  }

  Future<bool> updateAdvisory(AdvisoryModel a) async {
    try { await _firestoreService.updateDocument(AppConstants.advisoriesCollection, a.id, a.copyWith(updatedAt: DateTime.now()).toMap()); return true; }
    catch (e) { _errorMessage = 'Failed to update advisory.'; notifyListeners(); return false; }
  }

  Future<bool> deleteAdvisory(String id) async {
    try { await _firestoreService.deleteDocument(AppConstants.advisoriesCollection, id); return true; }
    catch (e) { _errorMessage = 'Failed to delete advisory.'; notifyListeners(); return false; }
  }

  Future<bool> togglePublish(AdvisoryModel a) async {
    try { await _firestoreService.updateDocument(AppConstants.advisoriesCollection, a.id, {'isPublished': !a.isPublished, 'updatedAt': DateTime.now()}); return true; }
    catch (e) { return false; }
  }

  Future<bool> toggleActive(AdvisoryModel a) async {
    try { await _firestoreService.updateDocument(AppConstants.advisoriesCollection, a.id, {'isActive': !a.isActive, 'updatedAt': DateTime.now()}); return true; }
    catch (e) { return false; }
  }

  void setSearchQuery(String q) { _searchQuery = q; notifyListeners(); }
  void setFilterType(String t) { _filterType = t; notifyListeners(); }
  void clearError() { _errorMessage = null; notifyListeners(); }

  @override
  void dispose() { _sub?.cancel(); _pubSub?.cancel(); super.dispose(); }
}
