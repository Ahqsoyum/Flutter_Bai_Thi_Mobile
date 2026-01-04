import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'user/login.dart';
import 'user/register.dart';
import 'navbar/navbar.dart';
import 'constants/route_names.dart';
import 'pages/category.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBG3hoSX38SIAOTo2ixPIzXPDV-KwBEsMY",
      authDomain: "exotic-shop-mobileapp.firebaseapp.com",
      databaseURL:
          "https://exotic-shop-mobileapp-default-rtdb.asia-southeast1.firebasedatabase.app",
      projectId: "exotic-shop-mobileapp",
      storageBucket: "exotic-shop-mobileapp.firebasestorage.app",
      messagingSenderId: "532144843494",
      appId: "1:532144843494:web:f7b1004492f930e9bf2927",
      measurementId: "G-24XCRKJPT5",
    ),
  );

   runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Reptile Exotic',
          theme: ThemeData(
            useMaterial3: false,
            primaryColor: const Color(0xFF4FACFE),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF4FACFE),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),

          // 🔥 AUTH GUARD TẠI ĐÂY
          home: auth.isLoggedIn
              ? const MainWrapper()
              : const LoginPage(),

          routes: {
            RouteNames.register: (_) => const RegisterPage(),
            RouteNames.category: (_) => const CategoryPage(),
          },
        );
      },
    );
  }
}
