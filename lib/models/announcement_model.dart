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
  final DateTime effectiveFrom;
  final DateTime? effectiveUntil;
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
    required this.effectiveFrom,
    this.effectiveUntil,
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
      effectiveFrom:
          (map['effectiveFrom'] as Timestamp?)?.toDate() ??
          (map['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      effectiveUntil: (map['effectiveUntil'] as Timestamp?)?.toDate(),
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
      'effectiveFrom': Timestamp.fromDate(effectiveFrom),
      'effectiveUntil':
          effectiveUntil != null ? Timestamp.fromDate(effectiveUntil!) : null,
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
    DateTime? effectiveFrom,
    DateTime? effectiveUntil,
    bool clearUntil = false,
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
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveUntil:
          clearUntil ? null : (effectiveUntil ?? this.effectiveUntil),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Returns the post status: 'Soon', 'Ongoing', or 'Ended'.
  String get status {
    final now = DateTime.now();
    if (now.isBefore(effectiveFrom)) return 'Soon';
    if (effectiveUntil != null && now.isAfter(effectiveUntil!)) return 'Ended';
    return 'Ongoing';
  }
}
