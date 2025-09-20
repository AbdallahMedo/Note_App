import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthExceptionHandler {
  static String handleException(FirebaseAuthException e) {
    switch (e.code) {
      case "invalid-email":
        return "Enter a valid email address.";
      case "user-disabled":
        return "This account has been disabled.";
      case "user-not-found":
        return "No account found for this email.";
      case "wrong-password":
        return "Incorrect password. Try again.";
      case "email-already-in-use":
        return "This email is already registered.";
      case "weak-password":
        return "Password must be at least 6 characters.";
      case "too-many-requests":
        return "Too many attempts. Try again later.";
      default:
        return "Authentication failed. Please try again.";
    }
  }
}
