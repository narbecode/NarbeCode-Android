import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- IMPORTANTE

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _paginaActual = 0;

  final List<Map<String, String>> _instrucciones = [
    {
      "titulo": "Bienvenido a FitApp",
      "descripcion":
          "Tu asistente nutricional inteligente. Registra tus comidas y alcanza tus metas corporales de forma científica.",
      "icono": "home_filled",
    },
    {
      "titulo": "Inteligencia Artificial",
      "descripcion":
          "Tómale una foto a tu plato o describe lo que comiste. Nuestra IA calculará las calorías y macronutrientes por ti.",
      "icono": "auto_awesome",
    },
    {
      "titulo": "Términos y Condiciones",
      "descripcion":
          "Al continuar, aceptas que los datos proporcionados por la IA son estimaciones. Consulta siempre a un nutricionista profesional.",
      "icono": "verified_user",
    },
  ];

  IconData _obtenerIcono(String nombre) {
    switch (nombre) {
      case 'home_filled':
        return Icons.fitness_center;
      case 'auto_awesome':
        return Icons.auto_awesome;
      case 'verified_user':
        return Icons.verified_user;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _paginaActual = index),
                itemCount: _instrucciones.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _obtenerIcono(_instrucciones[index]["icono"]!),
                            size: 100,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          _instrucciones[index]["titulo"]!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _instrucciones[index]["descripcion"]!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _instrucciones.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _paginaActual == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _paginaActual == index
                        ? Colors.green
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () async {
                    // <-- ASYNC AGREGADO AQUÍ
                    if (_paginaActual == _instrucciones.length - 1) {
                      // ====== GUARDAMOS EN LA MEMORIA ======
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('vio_intro', true);
                      // =====================================

                      if (mounted)
                        Navigator.pushReplacementNamed(context, '/login');
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _paginaActual == _instrucciones.length - 1
                        ? "Aceptar y Empezar"
                        : "Siguiente",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
