import 'package:flutter/material.dart';
import '../main.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  int _vasiCount = 0;
  final int _metaVasos = 8;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarContadorAgua();
  }

  String _fechaHoy() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _cargarContadorAgua() async {
    try {
      final userId = supabase.auth.currentUser!.id;
      final fecha = _fechaHoy();

      final data = await supabase
          .from('registro_agua')
          .select('cantidad_vasos')
          .eq('user_id', userId)
          .eq('fecha', fecha)
          .maybeSingle();

      setState(() {
        _vasiCount = (data?['cantidad_vasos'] as num?)?.toInt() ?? 0;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al cargar el registro de agua.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _guardarContadorAgua(int nuevoValor) async {
    try {
      final userId = supabase.auth.currentUser!.id;
      final fecha = _fechaHoy();

      await supabase.from('registro_agua').upsert({
        'user_id': userId,
        'fecha': fecha,
        'cantidad_vasos': nuevoValor,
      }, onConflict: 'user_id, fecha');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al guardar en la nube.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _incrementarAgua() {
    setState(() {
      _vasiCount++;
    });
    _guardarContadorAgua(_vasiCount);
  }

  void _decrementarAgua() {
    if (_vasiCount > 0) {
      setState(() {
        _vasiCount--;
      });
      _guardarContadorAgua(_vasiCount);
    }
  }

  @override
  Widget build(BuildContext context) {
    double progreso = _vasiCount / _metaVasos;
    if (progreso > 1.0) progreso = 1.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registro de Hidratación',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_drink, size: 100, color: Colors.blue),
                  const SizedBox(height: 24),
                  Text(
                    '$_vasiCount / $_metaVasos Vasos',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Meta diaria: 2 Litros (8 vasos)',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  LinearProgressIndicator(
                    value: progreso,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.blue,
                    ),
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FloatingActionButton(
                        onPressed: _decrementarAgua,
                        backgroundColor: Colors.red[100],
                        elevation: 2,
                        child: const Icon(Icons.remove, color: Colors.red),
                      ),
                      FloatingActionButton(
                        onPressed: _incrementarAgua,
                        backgroundColor: Colors.blue[100],
                        elevation: 2,
                        child: const Icon(Icons.add, color: Colors.blue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
