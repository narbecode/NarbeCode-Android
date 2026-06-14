import 'package:flutter/material.dart';
import '../widgets/calorie_circle.dart';
import '../widgets/macro_progress.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const int metaCalorias = 2000;
    const int consumidasCalorias = 1350;
    const int restantesCalorias = metaCalorias - consumidasCalorias;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi Progreso Diario',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Invocamos nuestro widget reutilizable circular
                    const CalorieCircle(
                      restantes: restantesCalorias,
                      porcentaje: consumidasCalorias / metaCalorias,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        const Text(
                          'Meta: $metaCalorias kcal',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          'Consumidas: $consumidasCalorias kcal',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Macronutrientes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    // Invocamos nuestros widgets lineales modulares
                    MacroProgress(
                      name: 'Proteínas',
                      progress: 0.7,
                      detail: '105g / 150g',
                      color: Colors.red,
                    ),
                    MacroProgress(
                      name: 'Carbohidratos',
                      progress: 0.5,
                      detail: '130g / 260g',
                      color: Colors.blue,
                    ),
                    MacroProgress(
                      name: 'Grasas',
                      progress: 0.4,
                      detail: '26g / 65g',
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
