import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Create an instance of Firebase Auth
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 1. Get the current user (to check if they are already logged in)
  User? get currentUser => _auth.currentUser;

  // 2. Stream to listen to auth state changes (Logged in vs Logged out)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 3. Sign Up with Email and Password
  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      return null; // Return null if successful
    } on FirebaseAuthException catch (e) {
      return e.message; // Return the error message if it fails
    } catch (e) {
      return "An unexpected error occurred. Please try again.";
    }
  }

  // 4. Sign In with Email and Password
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      return null; // Return null if successful
    } on FirebaseAuthException catch (e) {
      return e.message; // Return the error message if it fails
    } catch (e) {
      return "An unexpected error occurred. Please try again.";
    }
  }

  // 5. Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception("Failed to sign out");
    }
  }
}