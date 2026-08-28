import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fclub/core/services/auth/firebase_auth_service.dart';
import 'package:fclub/core/services/global_service.dart';
import 'package:fclub/feature/auth/data/model/auth_user.dart';
import 'package:fclub/feature/auth/data/model/firebase_user_profile.dart';

class AuthRepository {
  AuthRepository({
    required FirebaseAuthService firebaseAuthService,
    required GlobalService globalService,
    Future<void> Function()? sessionCleanup,
    FirebaseFirestore? firestore,
  }) : _firebaseAuthService = firebaseAuthService,
       _globalService = globalService,
       _sessionCleanup = sessionCleanup ?? _noSessionCleanup,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuthService _firebaseAuthService;
  final GlobalService _globalService;
  final Future<void> Function() _sessionCleanup;
  final FirebaseFirestore _firestore;

  static Future<void> _noSessionCleanup() async {}

  Stream<AuthUser?> authStateChanges() {
    return _firebaseAuthService.idTokenChanges().asyncMap((user) async {
      if (user == null) {
        await _clearLocalSession();
        return null;
      }

      final authUser = await _authUserWithProfile(user);
      final idToken = await user.getIdToken();
      await _globalService.setSession(user: authUser, idToken: idToken);

      return authUser;
    });
  }

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuthService.signInWithEmail(
        email: email,
        password: password,
      );
      return _authUserWithProfile(userCredential.user!);
    } on FirebaseAuthException catch (exception) {
      throw Exception(_mapFirebaseAuthException(exception));
    }
  }

  Future<AuthUser> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    User? createdUser;

    try {
      final normalizedEmail = email.trim().toLowerCase();
      final normalizedName = name.trim();
      final credential = await _firebaseAuthService.createUserWithEmail(
        email: normalizedEmail,
        password: password,
      );
      createdUser = credential.user;

      if (createdUser == null) {
        throw Exception('Firebase did not return the created user.');
      }

      await createdUser.updateDisplayName(normalizedName);

      final profile = FirebaseUserProfile(
        id: createdUser.uid,
        email: normalizedEmail,
        name: normalizedName,
      );
      await _firestore
          .collection('users')
          .doc(createdUser.uid)
          .set(profile.toFirestore());

      return _authUserWithProfile(createdUser);
    } on FirebaseAuthException catch (exception) {
      await _deleteCreatedUser(createdUser);
      throw Exception(_mapFirebaseAuthException(exception));
    } on FirebaseException catch (exception) {
      await _deleteCreatedUser(createdUser);
      throw Exception(
        exception.message ?? 'Could not create the user profile.',
      );
    } catch (error) {
      await _deleteCreatedUser(createdUser);
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuthService.sendPasswordResetEmail(
        email: email.trim().toLowerCase(),
      );
    } on FirebaseAuthException catch (exception) {
      throw Exception(_mapFirebaseAuthException(exception));
    }
  }

  Future<void> signOut() async {
    await _firebaseAuthService.signOut();
    await _clearLocalSession();
  }

  Future<void> _clearLocalSession() async {
    await Future.wait([_globalService.clearSession(), _sessionCleanup()]);
  }

  Future<void> _deleteCreatedUser(User? user) async {
    if (user == null) return;

    try {
      await user.delete();
    } catch (_) {
      // Preserve the original signup error if Firebase cannot roll back.
    }
  }

  Future<AuthUser> _authUserWithProfile(User user) async {
    final fallback = AuthUser.fromFirebaseUser(user);

    try {
      var profile = await _firestore.collection('users').doc(user.uid).get();
      if (!profile.exists && (user.email?.trim().isNotEmpty ?? false)) {
        final matchingProfile = await _firestore
            .collection('users')
            .where('email', isEqualTo: user.email!.trim().toLowerCase())
            .limit(1)
            .get();
        if (matchingProfile.docs.isNotEmpty) {
          profile = matchingProfile.docs.first;
        }
      }

      final data = profile.data();
      if (data == null) return fallback;

      return AuthUser(
        uid: user.uid,
        email: user.email,
        displayName: _firstNonEmpty(data, const [
          'displayName',
          'name',
          'username',
        ], fallback: user.displayName),
        photoUrl: _firstNonEmpty(data, const [
          'profilePic',
          'photoUrl',
          'photoURL',
          'image',
        ], fallback: user.photoURL),
        emailVerified: user.emailVerified,
      );
    } catch (_) {
      // A profile lookup must never prevent a valid Firebase session.
      return fallback;
    }
  }

  String? _firstNonEmpty(
    Map<String, dynamic> data,
    List<String> keys, {
    String? fallback,
  }) {
    for (final key in keys) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return fallback?.trim().isNotEmpty == true ? fallback!.trim() : null;
  }

  String _mapFirebaseAuthException(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'Invalid email format.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in Firebase.';
      default:
        return exception.message ?? 'Authentication failed. Please try again.';
    }
  }
}
