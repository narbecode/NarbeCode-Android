import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/navigation_menu.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zfvzmkketckbtbvhicrp.supabase.co',
    publishableKey: 'sb_publishable_HBqGau0XoddB5mnMYUPpWQ_rII7rGhA',
  );

  runApp(const FitApp());
}

class FitApp extends StatelessWidget {
  const FitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      initialRoute: "/login",
      routes: {
        "/login": (context) => const LoginScreen(),
        "/register": (context) => const RegisterScreen(),
        "/home": (context) => const NavigationMenu(),
        "/profile": (context) => const ProfileScreen(),
      },
    );
  }
}

// Acceso global al cliente de Supabase
final supabase = Supabase.instance.client;

// Esto es un solo comentario de prueba