import 'package:firebase_auth/firebase_auth.dart';
import '../../repositories/auth_repository.dart';
import '../handlers/exception_handler.dart';

class AuthService {
  final AuthRepository _authRepository;

  AuthService(this._authRepository);

  Future<User?> registerUser(String email, String password) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        throw Exception("Enter a valid email");
      }
      if (password.length < 6) {
        throw Exception("Password must be at least 6 characters");
      }

      return await _authRepository.register(email, password);
    } on FirebaseAuthException catch (e) {
      throw Exception(FirebaseAuthExceptionHandler.handleException(e));
    } catch (_) {
      throw Exception("Registration failed. Try again.");
    }
  }

  Future<User?> loginUser(String email, String password) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        throw Exception("Enter a valid email");
      }
      if (password.isEmpty) {
        throw Exception("Password cannot be empty");
      }

      return await _authRepository.login(email, password);
    } on FirebaseAuthException catch (e) {
      throw Exception(FirebaseAuthExceptionHandler.handleException(e));
    } catch (_) {
      throw Exception("Login failed. Try again.");
    }
  }

  Future<void> logoutUser() async {
    return _authRepository.logout();
  }

  Stream<User?> authStateChanges() => _authRepository.authStateChanges;
}
