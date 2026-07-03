import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/intro_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/navigation_menu.dart';
import 'screens/profile_screen.dart';
import 'screens/complete_profile_screen.dart'; // <-- NUEVA PANTALLA

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      statusBarColor: Colors.transparent,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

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
      initialRoute: "/splash",
      routes: {
        "/splash": (context) => const SplashScreen(),
        "/intro": (context) => const IntroScreen(),
        "/login": (context) => const LoginScreen(),
        "/register": (context) => const RegisterScreen(),
        "/complete_profile": (context) =>
            const CompleteProfileScreen(), // <-- NUEVA RUTA
        "/home": (context) => const NavigationMenu(),
        "/profile": (context) => const ProfileScreen(),
      },
    );
  }
}

final supabase = Supabase.instance.client;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _verificarEstado();
  }

  Future<void> _verificarEstado() async {
    final prefs = await SharedPreferences.getInstance();
    final vioIntro = prefs.getBool('vio_intro') ?? false;

    final usuario = supabase.auth.currentUser;
    bool perfilCompleto = false;

    // Si hay sesión iniciada, verificamos si existe su perfil en la base de datos
    if (usuario != null) {
      try {
        final data = await supabase
            .from('perfiles')
            .select('id')
            .eq('id', usuario.id)
            .maybeSingle();
        if (data != null) {
          perfilCompleto = true;
        }
      } catch (e) {
        debugPrint("Error verificando perfil: $e");
      }
    }

    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    // LÓGICA DE ENRUTAMIENTO MEJORADA:
    if (!vioIntro) {
      Navigator.pushReplacementNamed(context, '/intro');
    } else if (usuario == null) {
      Navigator.pushReplacementNamed(context, '/login');
    } else if (!perfilCompleto) {
      Navigator.pushReplacementNamed(
        context,
        '/complete_profile',
      ); // LO MANDA A COMPLETAR DATOS
    } else {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, size: 100, color: Colors.green),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Colors.green),
          ],
        ),
      ),
    );
  }
}
