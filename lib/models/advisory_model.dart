import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a public advisory.
class AdvisoryModel {
  final String id;
  final String title;
  final String content;
  final String type;
  final String severity;
  final DateTime effectiveFrom;
  final DateTime? effectiveUntil;
  final String authorId;
  final String authorName;
  final bool isActive;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AdvisoryModel({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    this.severity = 'low',
    required this.effectiveFrom,
    this.effectiveUntil,
    required this.authorId,
    required this.authorName,
    this.isActive = true,
    this.isPublished = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AdvisoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return AdvisoryModel(
      id: docId,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      type: map['type'] ?? 'General',
      severity: map['severity'] ?? 'low',
      effectiveFrom:
          (map['effectiveFrom'] as Timestamp?)?.toDate() ?? DateTime.now(),
      effectiveUntil: (map['effectiveUntil'] as Timestamp?)?.toDate(),
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      isActive: map['isActive'] ?? true,
      isPublished: map['isPublished'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'type': type,
      'severity': severity,
      'effectiveFrom': Timestamp.fromDate(effectiveFrom),
      'effectiveUntil':
          effectiveUntil != null ? Timestamp.fromDate(effectiveUntil!) : null,
      'authorId': authorId,
      'authorName': authorName,
      'isActive': isActive,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AdvisoryModel copyWith({
    String? id,
    String? title,
    String? content,
    String? type,
    String? severity,
    DateTime? effectiveFrom,
    DateTime? effectiveUntil,
    bool clearUntil = false,
    String? authorId,
    String? authorName,
    bool? isActive,
    bool? isPublished,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AdvisoryModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveUntil:
          clearUntil ? null : (effectiveUntil ?? this.effectiveUntil),
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      isActive: isActive ?? this.isActive,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Whether the advisory has expired.
  bool get isExpired {
    if (effectiveUntil == null) return false;
    return DateTime.now().isAfter(effectiveUntil!);
  }

  /// Returns the post status: 'Soon', 'Ongoing', or 'Ended'.
  String get status {
    final now = DateTime.now();
    if (now.isBefore(effectiveFrom)) return 'Soon';
    if (effectiveUntil != null && now.isAfter(effectiveUntil!)) return 'Ended';
    return 'Ongoing';
  }
}
