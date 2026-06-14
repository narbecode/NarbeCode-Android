import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Historial de Ingestas',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de Calendario Horizontal Simulado
            const Text(
              "Mayo 2026",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCalendarDay("22", "Mie", false),
                _buildCalendarDay("23", "Jue", false),
                _buildCalendarDay(
                  "24",
                  "Vie",
                  true,
                ), // Día seleccionado de muestra
                _buildCalendarDay("25", "Sáb", false),
                _buildCalendarDay("26", "Dom", false),
              ],
            ),
            const SizedBox(height: 28),

            // Resumen del día seleccionado
            const Text(
              "Resumen del 24 de Mayo",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Lista cronológica de comidas (Mock Data)
            _buildHistoryFoodCard(
              "Desayuno",
              "Avena con plátano",
              "340 kcal",
              Icons.wb_twilight,
              Colors.orange,
            ),
            _buildHistoryFoodCard(
              "Almuerzo",
              "Pechuga de pollo con arroz blanco",
              "650 kcal",
              Icons.wb_sunny,
              Colors.green,
            ),
            _buildHistoryFoodCard(
              "Snack",
              "Manzana y puñado de almendras",
              "160 kcal",
              Icons.apple,
              Colors.red,
            ),
            _buildHistoryFoodCard(
              "Cena",
              "Ensalada de atún con palta",
              "300 kcal",
              Icons.dark_mode,
              Colors.indigo,
            ),
          ],
        ),
      ),
    );
  }

  // Widget auxiliar para los días del calendario
  Widget _buildCalendarDay(String day, String weekday, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? Colors.green : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (!isSelected)
            const BoxShadow(color: Colors.black12, blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Text(
            weekday,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            day,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Widget auxiliar para las tarjetas de comidas históricas
  Widget _buildHistoryFoodCard(
    String time,
    String description,
    String kcal,
    IconData icon,
    Color iconColor,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: Text(
          kcal,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ),
    );
  }
}
