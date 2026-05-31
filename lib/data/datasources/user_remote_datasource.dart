import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> searchTeachers(String skill);
  Future<UserModel> getUserById(String uid);
  Future<void> updateUser(UserModel user);
  Stream<List<UserModel>> getTopTeachers();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final FirebaseFirestore firestore;

  UserRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<UserModel>> searchTeachers(String skill) async {
    // Query Firestore for users who teach this skill
    final snapshot = await firestore
        .collection('users')
        .where('skillsTeaching', arrayContains: skill)
        .where('rating', isGreaterThanOrEqualTo: 0.0)
        .orderBy('rating', descending: true)
        .limit(20)
        .get();

    // Convert each document to a UserModel
    return snapshot.docs
        .map((doc) => UserModel.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<UserModel> getUserById(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    if (!doc.exists) throw Exception('User not found');
    return UserModel.fromJson(doc.data()!);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await firestore
        .collection('users')
        .doc(user.uid)
        .update(user.toJson());
  }

  // Stream = real-time updates. Every time Firestore data changes,
  // the UI automatically rebuilds with new data
  @override
  Stream<List<UserModel>> getTopTeachers() {
    return firestore
        .collection('users')
        .where('skillsTeaching', isNotEqualTo: [])
        .orderBy('rating', descending: true)
        .limit(10)
        .snapshots() // this returns a Stream, not a Future
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromJson(doc.data()))
            .toList());
  }
}