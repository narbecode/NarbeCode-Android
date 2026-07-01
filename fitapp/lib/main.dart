import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- NUEVO: Necesario para controlar las barras del sistema
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/navigation_menu.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // MAGIA GLOBAL: Hace que la app sea Edge-to-Edge (Pantalla completa real)
  // La barra de navegación (abajo) heredará el modo oscuro/claro del celular
  // y la barra de estado (arriba) será transparente para que el notch no estorbe.
  // =========================================================================
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      statusBarColor: Colors.transparent,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Inicialización de Supabase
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
