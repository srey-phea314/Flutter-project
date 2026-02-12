import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// REGISTER EMAIL/PASSWORD WITH USERNAME
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String username,
    String? photoURL,
  }) async {
    UserCredential userCredential =
    await _auth.createUserWithEmailAndPassword(email: email, password: password);

    await userCredential.user?.updateDisplayName(username);
    if (photoURL != null && photoURL.isNotEmpty) {
      await userCredential.user?.updatePhotoURL(photoURL);
    }
    await userCredential.user?.reload();

    await _firestore.collection('users').doc(userCredential.user!.uid).set({
      'email': email,
      'username': username,
      'photoURL': photoURL ?? '',
      'role': 'user',
    });

    return userCredential;
  }

  /// LOGIN EMAIL/PASSWORD
  Future<UserCredential> loginWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// GOOGLE SIGN-IN (WORKS ON WEB + MOBILE)
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      // Web: use signInWithPopup
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');

      UserCredential userCredential = await _auth.signInWithPopup(googleProvider);

      // Firestore: create doc if doesn't exist
      final doc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
      if (!doc.exists) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': userCredential.user!.email,
          'username': userCredential.user!.displayName ?? 'User',
          'photoURL': userCredential.user!.photoURL ?? '',
          'role': 'user',
        });
      }

      return userCredential;
    } else {
      // Mobile: use google_sign_in plugin
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) throw Exception("Google Sign-In cancelled");

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      final doc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
      if (!doc.exists) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': userCredential.user!.email,
          'username': userCredential.user!.displayName ?? 'User',
          'photoURL': userCredential.user!.photoURL ?? '',
          'role': 'user',
        });
      }

      return userCredential;
    }
  }

  /// GUEST LOGIN (ANONYMOUS)
  Future<UserCredential> signInAsGuest() async {
    UserCredential userCredential = await _auth.signInAnonymously();

    final doc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
    if (!doc.exists) {
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': '',
        'username': 'Guest',
        'photoURL': '',
        'role': 'guest',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return userCredential;
  }

  /// SIGN OUT
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// CURRENT USER
  User? get currentUser => _auth.currentUser;
}
