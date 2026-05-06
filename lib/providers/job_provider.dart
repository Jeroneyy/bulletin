import 'dart:async';
import 'package:flutter/material.dart';
import '../models/job_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

class JobProvider extends ChangeNotifier {
  final FirestoreService _fs = FirestoreService();
  List<JobModel> _jobs = [];
  List<JobModel> _publishedJobs = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterType = 'All';
  StreamSubscription? _sub;
  StreamSubscription? _pubSub;

  List<JobModel> get jobs => _filtered;
  List<JobModel> get allJobs => _jobs;
  List<JobModel> get publishedJobs => _filteredPublished;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalCount => _jobs.length;
  int get activeCount => _jobs.where((j) => !j.isExpired && j.isPublished).length;

  List<JobModel> get _filtered {
    var list = _jobs;
    if (_filterType != 'All') list = list.where((j) => j.type == _filterType).toList();
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((j) => j.title.toLowerCase().contains(q) || j.company.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  List<JobModel> get _filteredPublished {
    var list = _publishedJobs;
    if (_filterType != 'All') list = list.where((j) => j.type == _filterType).toList();
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((j) => j.title.toLowerCase().contains(q) || j.company.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  void initStream() {
    _sub?.cancel();
    _isLoading = true;
    notifyListeners();
    _sub = _fs.getStream(AppConstants.jobsCollection).listen((snap) {
      _jobs = snap.docs.map((d) => JobModel.fromMap(d.data(), d.id)).toList();
      _isLoading = false;
      notifyListeners();
    });
  }

  void initPublicStream() {
    _pubSub?.cancel();
    _isLoading = true;
    notifyListeners();
    _pubSub = _fs.getPublishedStream(AppConstants.jobsCollection).listen((snap) {
      _publishedJobs = snap.docs.map((d) => JobModel.fromMap(d.data(), d.id)).toList();
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> addJob(JobModel j) async {
    try { await _fs.addDocument(AppConstants.jobsCollection, j.toMap()); return true; }
    catch (e) { _errorMessage = 'Failed to create job.'; notifyListeners(); return false; }
  }

  Future<bool> updateJob(JobModel j) async {
    try { await _fs.updateDocument(AppConstants.jobsCollection, j.id, j.copyWith(updatedAt: DateTime.now()).toMap()); return true; }
    catch (e) { _errorMessage = 'Failed to update job.'; notifyListeners(); return false; }
  }

  Future<bool> deleteJob(String id) async {
    try { await _fs.deleteDocument(AppConstants.jobsCollection, id); return true; }
    catch (e) { _errorMessage = 'Failed to delete job.'; notifyListeners(); return false; }
  }

  Future<bool> togglePublish(JobModel j) async {
    try { await _fs.updateDocument(AppConstants.jobsCollection, j.id, {'isPublished': !j.isPublished, 'updatedAt': DateTime.now()}); return true; }
    catch (e) { return false; }
  }

  void setSearchQuery(String q) { _searchQuery = q; notifyListeners(); }
  void setFilterType(String t) { _filterType = t; notifyListeners(); }
  void clearError() { _errorMessage = null; notifyListeners(); }

  @override
  void dispose() { _sub?.cancel(); _pubSub?.cancel(); super.dispose(); }
}
