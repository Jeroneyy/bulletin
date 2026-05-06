import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic Firestore CRUD service for all collections.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Get a reference to a collection.
  CollectionReference<Map<String, dynamic>> collection(String name) {
    return _db.collection(name);
  }

  /// Add a new document to a collection.
  Future<DocumentReference<Map<String, dynamic>>> addDocument(
    String collectionName,
    Map<String, dynamic> data,
  ) async {
    return await _db.collection(collectionName).add(data);
  }

  /// Update an existing document.
  Future<void> updateDocument(
    String collectionName,
    String docId,
    Map<String, dynamic> data,
  ) async {
    await _db.collection(collectionName).doc(docId).update(data);
  }

  /// Delete a document.
  Future<void> deleteDocument(String collectionName, String docId) async {
    await _db.collection(collectionName).doc(docId).delete();
  }

  /// Set a document (create or overwrite).
  Future<void> setDocument(
    String collectionName,
    String docId,
    Map<String, dynamic> data, {
    bool merge = true,
  }) async {
    await _db
        .collection(collectionName)
        .doc(docId)
        .set(data, SetOptions(merge: merge));
  }

  /// Get a single document by ID.
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(
    String collectionName,
    String docId,
  ) async {
    return await _db.collection(collectionName).doc(docId).get();
  }

  /// Get a real-time stream of all documents in a collection,
  /// ordered by [orderBy] descending.
  Stream<QuerySnapshot<Map<String, dynamic>>> getStream(
    String collectionName, {
    String orderBy = 'createdAt',
    bool descending = true,
  }) {
    return _db
        .collection(collectionName)
        .orderBy(orderBy, descending: descending)
        .snapshots();
  }

  /// Get a stream of published documents only.
  /// Note: ordering is done client-side in providers to avoid
  /// requiring composite Firestore indexes.
  Stream<QuerySnapshot<Map<String, dynamic>>> getPublishedStream(
    String collectionName, {
    String orderBy = 'createdAt',
    bool descending = true,
  }) {
    return _db
        .collection(collectionName)
        .where('isPublished', isEqualTo: true)
        .snapshots();
  }

  /// Get a one-time fetch of all documents.
  Future<QuerySnapshot<Map<String, dynamic>>> getDocuments(
    String collectionName, {
    String orderBy = 'createdAt',
    bool descending = true,
    int? limit,
  }) async {
    Query<Map<String, dynamic>> query = _db
        .collection(collectionName)
        .orderBy(orderBy, descending: descending);

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.get();
  }
}
