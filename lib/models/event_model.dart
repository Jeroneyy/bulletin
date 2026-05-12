import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a barangay event.
class EventModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime eventDate;
  final DateTime? eventEndDate;
  final String category;
  final String? imageBase64;
  final List<String> targetAttendees;
  final String authorId;
  final String authorName;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.eventDate,
    this.eventEndDate,
    required this.category,
    this.imageBase64,
    this.targetAttendees = const [],
    required this.authorId,
    required this.authorName,
    this.isPublished = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventModel.fromMap(Map<String, dynamic> map, String docId) {
    return EventModel(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      eventDate:
          (map['eventDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      eventEndDate: (map['eventEndDate'] as Timestamp?)?.toDate(),
      category: map['category'] ?? 'Community',
      imageBase64: map['imageBase64'],
      targetAttendees: List<String>.from(map['targetAttendees'] ?? []),
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      isPublished: map['isPublished'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'eventDate': Timestamp.fromDate(eventDate),
      'eventEndDate':
          eventEndDate != null ? Timestamp.fromDate(eventEndDate!) : null,
      'category': category,
      'imageBase64': imageBase64,
      'targetAttendees': targetAttendees,
      'authorId': authorId,
      'authorName': authorName,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    DateTime? eventDate,
    DateTime? eventEndDate,
    bool clearEndDate = false,
    String? category,
    String? imageBase64,
    bool clearImage = false,
    List<String>? targetAttendees,
    String? authorId,
    String? authorName,
    bool? isPublished,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      eventDate: eventDate ?? this.eventDate,
      eventEndDate:
          clearEndDate ? null : (eventEndDate ?? this.eventEndDate),
      category: category ?? this.category,
      imageBase64: clearImage ? null : (imageBase64 ?? this.imageBase64),
      targetAttendees: targetAttendees ?? this.targetAttendees,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Whether the event is upcoming (hasn't started yet).
  bool get isUpcoming => eventDate.isAfter(DateTime.now());

  /// Whether the event is currently ongoing.
  bool get isOngoing {
    final now = DateTime.now();
    if (eventEndDate != null) {
      return now.isAfter(eventDate) && now.isBefore(eventEndDate!);
    }
    return now.isAfter(eventDate) &&
        now.isBefore(eventDate.add(const Duration(hours: 24)));
  }

  /// Returns the post status: 'Soon', 'Ongoing', or 'Ended'.
  String get status {
    final now = DateTime.now();
    if (now.isBefore(eventDate)) return 'Soon';
    if (eventEndDate != null && now.isAfter(eventEndDate!)) return 'Ended';
    // No end date — treat as ended after 24h
    if (eventEndDate == null && now.isAfter(eventDate.add(const Duration(hours: 24)))) return 'Ended';
    return 'Ongoing';
  }

  /// Formatted attendees string for display.
  String get attendeesDisplay {
    if (targetAttendees.isEmpty) return 'Open to all';
    return targetAttendees.join(', ');
  }
}
