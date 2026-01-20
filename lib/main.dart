import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAJJfNaXmJbDOIu7fodU0wGvRPrBwBArSo",
      authDomain: "beautyapp-68093.firebaseapp.com",
      projectId: "beautyapp-68093",
      storageBucket: "beautyapp-68093.firebasestorage.app",
      messagingSenderId: "1030123333803",
      appId: "1:1030123333803:web:7ea4a6a9305e47b8c6afee",
    ),
  );
  runApp(const ProviderScope(child: BeautyApp()));
}

class BeautyApp extends StatelessWidget {
  const BeautyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beauty Store',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
