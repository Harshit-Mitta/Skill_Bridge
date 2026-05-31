import 'package:cloud_firestore/cloud_firestore.dart';

// UserModel represents a user document stored in Firestore
// It maps between Dart objects and Firestore JSON documents
class UserModel {
  final String uid;           // unique Firebase Auth ID
  final String name;
  final String email;
  final String profilePicUrl;
  final List<String> skillsTeaching;  // skills this user can teach
  final List<String> skillsLearning;  // skills this user wants to learn
  final double rating;
  final int totalSessions;
  final int hourlyRate;        // in INR
  final String bio;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profilePicUrl = '',
    this.skillsTeaching = const [],
    this.skillsLearning = const [],
    this.rating = 0.0,
    this.totalSessions = 0,
    this.hourlyRate = 200,
    this.bio = '',
    required this.createdAt,
  });

  // fromJson: called when READING from Firestore
  // Firestore returns a Map<String, dynamic> — we convert it to UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profilePicUrl: json['profilePicUrl'] as String? ?? '',
      skillsTeaching: List<String>.from(json['skillsTeaching'] ?? []),
      skillsLearning: List<String>.from(json['skillsLearning'] ?? []),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalSessions: json['totalSessions'] as int? ?? 0,
      hourlyRate: json['hourlyRate'] as int? ?? 200,
      bio: json['bio'] as String? ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // toJson: called when WRITING to Firestore
  // Converts UserModel to a Map that Firestore understands
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profilePicUrl': profilePicUrl,
      'skillsTeaching': skillsTeaching,
      'skillsLearning': skillsLearning,
      'rating': rating,
      'totalSessions': totalSessions,
      'hourlyRate': hourlyRate,
      'bio': bio,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // copyWith: creates a new UserModel with some fields changed
  // Used to update user data without mutating the original
  UserModel copyWith({
    String? name,
    String? bio,
    List<String>? skillsTeaching,
    List<String>? skillsLearning,
    int? hourlyRate,
    String? profilePicUrl,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      skillsTeaching: skillsTeaching ?? this.skillsTeaching,
      skillsLearning: skillsLearning ?? this.skillsLearning,
      rating: rating,
      totalSessions: totalSessions,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      bio: bio ?? this.bio,
      createdAt: createdAt,
    );
  }
}