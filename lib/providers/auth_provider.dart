import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/auth_service.dart';

class AuthProvider extends GetxController {
  final AuthService _authService;

  AuthProvider(this._authService);

  var user = Rxn<User>();
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    // keep track of firebase user
    _authService.authStateChanges().listen((u) {
      user.value = u;
    });
  }

  Future<void> register(String email, String password) async {
    await _authAction(() => _authService.registerUser(email, password));
  }

  Future<void> login(String email, String password, {bool rememberMe = false}) async {
    await _authAction(() async {
      await _authService.loginUser(email, password);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('rememberMe', rememberMe);
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rememberMe', false);
    await _authService.logoutUser();
  }

  Future<void> _authAction(Future<void> Function() action) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await action();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Decide initial route at splash
  Future<String> checkInitialRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool('rememberMe') ?? false;

    if (rememberMe && FirebaseAuth.instance.currentUser != null) {
      return '/home';
    } else {
      return '/login';
    }
  }
}
