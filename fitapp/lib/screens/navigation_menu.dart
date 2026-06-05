import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'water_screen.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  int _selectedIndex = 0; // Guarda la pestaña activa

  // Lista de pantallas asociadas a cada icono
  final List<Widget> _screens = [
    const DashboardScreen(),
    const WaterScreen(), // El módulo interactivo de hidratación
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex], // Muestra la pantalla según el índice
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index; // Cambia la pestaña activa y redibuja
          });
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.local_drink), label: 'Agua'),
        ],
      ),
    );
  }
}
