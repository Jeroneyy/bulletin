import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a barangay announcement.
class AnnouncementModel {
  final String id;
  final String title;
  final String content;
  final String category;
  final String priority;
  final String? imageBase64;
  final String authorId;
  final String authorName;
  final bool isPinned;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.priority = 'normal',
    this.imageBase64,
    required this.authorId,
    required this.authorName,
    this.isPinned = false,
    this.isPublished = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnnouncementModel.fromMap(Map<String, dynamic> map, String docId) {
    return AnnouncementModel(
      id: docId,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      category: map['category'] ?? 'General',
      priority: map['priority'] ?? 'normal',
      imageBase64: map['imageBase64'],
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      isPinned: map['isPinned'] ?? false,
      isPublished: map['isPublished'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'priority': priority,
      'imageBase64': imageBase64,
      'authorId': authorId,
      'authorName': authorName,
      'isPinned': isPinned,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AnnouncementModel copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    String? priority,
    String? imageBase64,
    bool clearImage = false,
    String? authorId,
    String? authorName,
    bool? isPinned,
    bool? isPublished,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      imageBase64: clearImage ? null : (imageBase64 ?? this.imageBase64),
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      isPinned: isPinned ?? this.isPinned,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
