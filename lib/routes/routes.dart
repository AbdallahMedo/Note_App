import 'package:get/get.dart';
import 'package:note_app/views/auth/login_view.dart';
import 'package:note_app/views/auth/register_view.dart';
import 'package:note_app/views/home/home_view.dart';
import 'package:note_app/views/splash/splash_view.dart';

class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';

  static final routes = [
    GetPage(name: splash, page: () => const SplashView()),
    GetPage(name: login, page: () => const LoginView()),
    GetPage(name: register, page: () => const RegisterView()),
    GetPage(name: home, page: () => const HomeView()),
  ];
}
