import 'package:flutter/material.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  // Estado local: Guarda cuántos vasos de agua se han tomado hoy
  int _vasiCount = 0;

  void _agregarVaso() {
    setState(() {
      _vasiCount++; // Incrementa y le avisa a Flutter que redibuje la pantalla
    });
  }

  void _quitarVaso() {
    if (_vasiCount > 0) {
      setState(() {
        _vasiCount--; // Decrementa controlando que no baje de cero
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Control de Hidratación',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_drink, size: 100, color: Colors.blue),
            const SizedBox(height: 24),
            const Text(
              'Has consumido:',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              '$_vasiCount vasos',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const Text(
              'Meta diaria: 8 vasos',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),

            // Botones interactivos
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Botón de restar
                IconButton.filled(
                  onPressed: _quitarVaso,
                  icon: const Icon(Icons.remove),
                  style: IconButton.styleFrom(backgroundColor: Colors.red[400]),
                  iconSize: 32,
                ),
                const SizedBox(width: 40),
                // Botón de sumar
                IconButton.filled(
                  onPressed: _agregarVaso,
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(backgroundColor: Colors.blue),
                  iconSize: 32,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
