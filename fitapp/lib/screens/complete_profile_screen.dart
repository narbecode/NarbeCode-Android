import 'package:flutter/material.dart';
import '../main.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  double _pesoKg = 70.0;
  double _estaturaM = 1.70;
  int _edad = 20;
  String _objetivo = 'Perder peso';
  bool _isLoading = false;

  final List<String> _opcionesObjetivo = [
    'Perder peso',
    'Mantener peso',
    'Ganar masa muscular',
  ];

  @override
  void initState() {
    super.initState();
    // Magia UX: Intentamos sacar el nombre directo de Google
    final metadata = supabase.auth.currentUser?.userMetadata;
    final googleName = metadata?['full_name'] ?? metadata?['name'] ?? '';
    _nombreController.text = googleName;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _guardarPerfilInicial() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id;

      await supabase.from('perfiles').upsert({
        'id': userId,
        'nombre_completo': _nombreController.text.trim(),
        'peso_kg': _pesoKg,
        'estatura_m': _estaturaM,
        'edad': _edad,
        'objetivo': _objetivo,
      });

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al guardar los datos'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Completa tu Perfil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        automaticallyImplyLeading:
            false, // Oculta el botón de retroceso para obligar a completarlo
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "¡Ya casi terminamos!",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Necesitamos unos datos mínimos para personalizar tu experiencia. No puedes dejarlos en blanco.",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 32),

                  // CAMPO NOMBRE (OBLIGATORIO)
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: "Nombre completo *",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es obligatorio';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // SELECTOR DE OBJETIVO
                  DropdownButtonFormField<String>(
                    value: _objetivo,
                    decoration: const InputDecoration(
                      labelText: "Objetivo Principal",
                      prefixIcon: Icon(Icons.track_changes),
                      border: OutlineInputBorder(),
                    ),
                    items: _opcionesObjetivo.map((String opcion) {
                      return DropdownMenuItem(
                        value: opcion,
                        child: Text(opcion),
                      );
                    }).toList(),
                    onChanged: (String? nuevoValor) {
                      if (nuevoValor != null)
                        setState(() => _objetivo = nuevoValor);
                    },
                  ),
                  const SizedBox(height: 24),

                  // SLIDERS PARA DATOS FÍSICOS
                  Text(
                    "Peso: ${_pesoKg.toStringAsFixed(1)} kg",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _pesoKg,
                    min: 40.0,
                    max: 150.0,
                    divisions: 110,
                    activeColor: Colors.green,
                    label: _pesoKg.toStringAsFixed(1),
                    onChanged: (val) => setState(() => _pesoKg = val),
                  ),

                  Text(
                    "Estatura: ${_estaturaM.toStringAsFixed(2)} m",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _estaturaM,
                    min: 1.40,
                    max: 2.20,
                    divisions: 80,
                    activeColor: Colors.green,
                    label: _estaturaM.toStringAsFixed(2),
                    onChanged: (val) => setState(() => _estaturaM = val),
                  ),

                  Text(
                    "Edad: $_edad años",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    value: _edad.toDouble(),
                    min: 12,
                    max: 90,
                    divisions: 78,
                    activeColor: Colors.green,
                    label: _edad.toString(),
                    onChanged: (val) => setState(() => _edad = val.toInt()),
                  ),

                  const SizedBox(height: 32),

                  // BOTÓN GUARDAR
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _guardarPerfilInicial,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Guardar y Entrar",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
