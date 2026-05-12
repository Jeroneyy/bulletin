import 'package:cloud_firestore/cloud_firestore.dart';

/// Model representing a system user (admin or staff).
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String role; // 'admin' or 'staff'
  final bool isApproved;
  final DateTime createdAt;
  final DateTime lastLogin;
  final String? photoBase64; // Base64-encoded profile photo

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.role = 'staff',
    this.isApproved = false,
    required this.createdAt,
    required this.lastLogin,
    this.photoBase64,
  });

  /// Whether the user has admin privileges.
  bool get isAdmin => role == 'admin';

  /// Whether the user is a regular staff member.
  bool get isStaff => role == 'staff';

  /// Whether the user has a profile photo.
  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;

  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    return UserModel(
      uid: docId,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      role: map['role'] ?? 'staff',
      isApproved: map['isApproved'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLogin: (map['lastLogin'] as Timestamp?)?.toDate() ?? DateTime.now(),
      photoBase64: map['photoBase64'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role,
      'isApproved': isApproved,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLogin': Timestamp.fromDate(lastLogin),
      if (photoBase64 != null) 'photoBase64': photoBase64,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? role,
    bool? isApproved,
    DateTime? createdAt,
    DateTime? lastLogin,
    String? photoBase64,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      photoBase64: photoBase64 ?? this.photoBase64,
    );
  }
}
