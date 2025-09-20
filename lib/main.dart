import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:note_app/providers/auth_provider.dart';
import 'package:note_app/repositories/auth_repository.dart';
import 'core/services/auth_service.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'providers/folder_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Load folders
  final folderProvider = FolderProvider();
  await folderProvider.loadFolders();

  // Auth init
  final authRepo = AuthRepository();
  final authService = AuthService(authRepo);
  Get.put(AuthProvider(authService));
  runApp(const MyApp());
}
