import 'package:flutter/material.dart';

class CalorieCircle extends StatelessWidget {
  final int restantes;
  final double porcentaje;

  const CalorieCircle({
    super.key,
    required this.restantes,
    required this.porcentaje,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: CircularProgressIndicator(
            value: porcentaje,
            strokeWidth: 12,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$restantes',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Text('kcal restantes', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}
