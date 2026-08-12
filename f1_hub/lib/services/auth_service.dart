import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'notification_service.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // The server client ID is required for Google Sign-In on Android
  // (use the Web OAuth 2.0 Client ID from Google Cloud Console / Firebase settings)
  static const _webClientId =
      '131260917402-31q1bdc9tj8p1cvfcl581s17nof62vs9.apps.googleusercontent.com';

  /// Returns the current auth state stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently signed-in user (null if not signed in)
  static User? get currentUser => _auth.currentUser;

  // ---------------------------------------------------------------------------
  // Email / Password — Smart Login OR Register
  // ---------------------------------------------------------------------------

  /// Tries to sign the user in. If no account exists with that email,
  /// automatically creates one. Returns null on success, or an error string.
  static Future<String?> signInOrRegisterWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // Attempt sign-in first
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password, // Do NOT trim passwords — users may have intentional spaces
      );
      NotificationService.instance.registerToken();
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        // No account found — create one
        return await _registerWithEmail(email: email, password: password);
      } else if (e.code == 'wrong-password') {
        return 'Incorrect password. Please try again.';
      } else if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        return 'Too many attempts. Please try again later.';
      } else {
        return e.message ?? 'Authentication failed. Please try again.';
      }
    }
  }

  static Future<String?> _registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password, // Do NOT trim passwords
      );
      NotificationService.instance.registerToken();
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return 'Password must be at least 6 characters.';
      } else if (e.code == 'email-already-in-use') {
        return 'An account already exists for this email.';
      } else {
        return e.message ?? 'Registration failed. Please try again.';
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Password Reset
  // ---------------------------------------------------------------------------

  /// Sends a password reset email to the given address.
  /// Returns null on success, or a user-facing error string on failure.
  static Future<String?> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        // Do NOT reveal that the email doesn't exist (security best practice)
        return null; // Treat as success to prevent email enumeration
      } else if (e.code == 'invalid-email') {
        return 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        return 'Too many attempts. Please try again later.';
      } else {
        return e.message ?? 'Failed to send reset email. Please try again.';
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Google Sign-In (v7 API using GoogleSignIn.instance)
  // ---------------------------------------------------------------------------

  static Future<String?> signInWithGoogle() async {
    try {
      // Initialize with server client ID (web OAuth client ID)
      await GoogleSignIn.instance.initialize(
        serverClientId: _webClientId,
      );

      // Trigger the authentication flow
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      // Get the id token for Firebase credential
      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      NotificationService.instance.registerToken();
      return null; // success
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return 'Sign-in was cancelled.';
      }
      return 'Google sign-in failed. Please try again.';
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google sign-in failed. Please try again.';
    } catch (e) {
      return 'Google sign-in failed. Please try again.';
    }
  }

  // ---------------------------------------------------------------------------
  // Sign Out
  // ---------------------------------------------------------------------------

  static Future<void> signOut() async {
    try {
      final email = _auth.currentUser?.email;
      if (email != null && email.isNotEmpty) {
        // Deregister FCM token from backend so old account stops receiving notifications
        await NotificationService.instance.deregisterToken(email: email);
      }
    } catch (e) {
      // Non-critical — proceed with sign-out regardless
    }
    await Future.wait([
      _auth.signOut(),
      GoogleSignIn.instance.signOut(),
    ]);
  }
}
