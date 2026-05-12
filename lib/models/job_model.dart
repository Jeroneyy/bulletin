import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a job opportunity posting.
class JobModel {
  final String id;
  final String title;
  final String company;
  final String description;
  final String requirements;
  final String location;
  final String? salary;
  final String type;
  final String contactInfo;
  final DateTime effectiveFrom;
  final DateTime? deadline;
  final String authorId;
  final String authorName;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JobModel({
    required this.id,
    required this.title,
    required this.company,
    required this.description,
    required this.requirements,
    required this.location,
    this.salary,
    required this.type,
    required this.contactInfo,
    required this.effectiveFrom,
    this.deadline,
    required this.authorId,
    required this.authorName,
    this.isPublished = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JobModel.fromMap(Map<String, dynamic> map, String docId) {
    return JobModel(
      id: docId,
      title: map['title'] ?? '',
      company: map['company'] ?? '',
      description: map['description'] ?? '',
      requirements: map['requirements'] ?? '',
      location: map['location'] ?? '',
      salary: map['salary'],
      type: map['type'] ?? 'Full-time',
      contactInfo: map['contactInfo'] ?? '',
      effectiveFrom:
          (map['effectiveFrom'] as Timestamp?)?.toDate() ??
          (map['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      deadline: (map['deadline'] as Timestamp?)?.toDate(),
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
      'company': company,
      'description': description,
      'requirements': requirements,
      'location': location,
      'salary': salary,
      'type': type,
      'contactInfo': contactInfo,
      'effectiveFrom': Timestamp.fromDate(effectiveFrom),
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'authorId': authorId,
      'authorName': authorName,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  JobModel copyWith({
    String? id,
    String? title,
    String? company,
    String? description,
    String? requirements,
    String? location,
    String? salary,
    bool clearSalary = false,
    String? type,
    String? contactInfo,
    DateTime? effectiveFrom,
    DateTime? deadline,
    bool clearDeadline = false,
    String? authorId,
    String? authorName,
    bool? isPublished,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      description: description ?? this.description,
      requirements: requirements ?? this.requirements,
      location: location ?? this.location,
      salary: clearSalary ? null : (salary ?? this.salary),
      type: type ?? this.type,
      contactInfo: contactInfo ?? this.contactInfo,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      isPublished: isPublished ?? this.isPublished,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Whether the job posting has passed its deadline.
  bool get isExpired {
    if (deadline == null) return false;
    return DateTime.now().isAfter(deadline!);
  }

  /// Days remaining until deadline.
  int? get daysRemaining {
    if (deadline == null) return null;
    return deadline!.difference(DateTime.now()).inDays;
  }

  /// Returns the post status: 'Soon', 'Ongoing', or 'Ended'.
  String get status {
    final now = DateTime.now();
    if (now.isBefore(effectiveFrom)) return 'Soon';
    if (deadline != null && now.isAfter(deadline!)) return 'Ended';
    return 'Ongoing';
  }
}
