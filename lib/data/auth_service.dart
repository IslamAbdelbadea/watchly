import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Auth plus the `users/{uid}` profile document.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  /// Firebase can be unavailable (no platform plugin in tests, or a failed
  /// init). Everything below degrades to "signed out" instead of crashing.
  bool get isAvailable {
    try {
      FirebaseAuth.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges {
    if (!isAvailable) return Stream<User?>.value(null);
    return _auth.authStateChanges();
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
    int avatarIndex = 0,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      try {
        await _db.collection('users').doc(user.uid).set({
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'gender': 'not_selected',
          'about_me': '',
          'avatar_index': avatarIndex,
          'created_at': DateTime.now().toIso8601String(),
          'watchlist': <String>[],
          'history': <String>[],
          'favorites': <String>[],
        });
      } catch (_) {
        // The account exists even if the profile document failed.
      }
    }
    return credential;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> reloadUser() async => _auth.currentUser?.reload();

  Future<void> signOut() => _auth.signOut();

  Future<Map<String, dynamic>?> fetchProfile() async {
    if (!isAvailable) return null;
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      return doc.data();
    } catch (_) {
      return null;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).set({
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.updateDisplayName(name);
    await updateProfile({'name': name});
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    final email = user.email;
    if (email == null) throw StateError('No email on account');
    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final email = user.email;
    if (email != null) {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
    }
    try {
      await _db.collection('users').doc(user.uid).delete();
    } catch (_) {
      // Deleting the auth account matters more than the profile document.
    }
    await user.delete();
  }
}

/// Maps a Firebase error to a string-table key so the UI can translate it.
String authErrorKey(Object error) {
  if (error is! FirebaseAuthException) return 'err_generic';
  switch (error.code) {
    case 'invalid-email':
      return 'err_invalid_email';
    case 'user-not-found':
      return 'err_user_not_found';
    case 'wrong-password':
    case 'invalid-credential':
      return 'err_wrong_password';
    case 'email-already-in-use':
      return 'err_email_in_use';
    case 'weak-password':
      return 'err_weak_password';
    case 'too-many-requests':
      return 'err_too_many';
    case 'network-request-failed':
      return 'err_network';
    case 'user-disabled':
      return 'err_disabled';
    case 'requires-recent-login':
      return 'err_recent_login';
    case 'operation-not-allowed':
      return 'err_not_allowed';
    default:
      return 'err_generic';
  }
}
