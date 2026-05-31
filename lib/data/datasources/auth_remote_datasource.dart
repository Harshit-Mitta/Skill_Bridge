import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

// This is where all actual Firebase calls live
// NO business logic here — only Firebase API calls
abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> registerWithEmail(String name, String email, String password);
  Future<UserModel?> getCurrentUser();
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  Future<UserModel> signInWithGoogle() async {
    // Step 1: Open Google sign-in dialog
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) throw Exception('Google sign-in cancelled');

    // Step 2: Get credentials
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    // Step 3: Create Firebase credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Step 4: Sign into Firebase
    final UserCredential result =
        await firebaseAuth.signInWithCredential(credential);
    final User firebaseUser = result.user!;

    // Step 5: Check if user already exists in Firestore
    final docRef = firestore.collection('users').doc(firebaseUser.uid);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      // New user — create profile document
      final newUser = UserModel(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        profilePicUrl: firebaseUser.photoURL ?? '',
        createdAt: DateTime.now(),
      );
      await docRef.set(newUser.toJson());
      return newUser;
    } else {
      // Existing user — return their profile
      return UserModel.fromJson(docSnap.data()!);
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final User? firebaseUser = firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    final doc = await firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();
    return doc.exists ? UserModel.fromJson(doc.data()!) : null;
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await firebaseAuth.signOut();
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    final result = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await firestore
        .collection('users')
        .doc(result.user!.uid)
        .get();
    return UserModel.fromJson(doc.data()!);
  }

  @override
  Future<UserModel> registerWithEmail(
      String name, String email, String password) async {
    final result = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final newUser = UserModel(
      uid: result.user!.uid,
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );
    await firestore
        .collection('users')
        .doc(newUser.uid)
        .set(newUser.toJson());
    return newUser;
  }
}