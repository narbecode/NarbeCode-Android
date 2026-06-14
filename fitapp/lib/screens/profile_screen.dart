import 'package:flutter/material.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _nombreCompleto = '';
  double _pesoKg = 70.0;
  double _estaturaM = 1.70;
  int _edad = 20;
  String _objetivo = 'Déficit Calórico';
  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _opcionesObjetivo = [
    'Déficit Calórico',
    'Mantenimiento',
    'Superávit Calórico',
  ];

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    try {
      final userId = supabase.auth.currentUser!.id;

      final data = await supabase
          .from('perfiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (data != null) {
        setState(() {
          _nombreCompleto = data['nombre_completo'] ?? '';
          _pesoKg = (data['peso_kg'] as num?)?.toDouble() ?? 70.0;
          _estaturaM = (data['estatura_m'] as num?)?.toDouble() ?? 1.70;
          _edad = (data['edad'] as num?)?.toInt() ?? 20;
          _objetivo = data['objetivo'] ?? 'Déficit Calórico';
        });
      } else {
        // Fallback: lee el nombre de los metadatos de Auth si no existe perfil
        final nombre =
            supabase.auth.currentUser?.userMetadata?['nombre_completo'] ?? '';
        setState(() {
          _nombreCompleto = nombre;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al cargar el perfil.'),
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

  Future<void> _guardarPerfil() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final userId = supabase.auth.currentUser!.id;

      await supabase.from('perfiles').upsert({
        'id': userId,
        'nombre_completo': _nombreCompleto,
        'peso_kg': _pesoKg,
        'estatura_m': _estaturaM,
        'edad': _edad,
        'objetivo': _objetivo,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Perfil guardado exitosamente!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _cerrarSesion() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, "/login");
    }
  }

  Future<void> _editarTexto(
    String titulo,
    String valorActual,
    ValueChanged<String> onGuardar,
  ) async {
    final controller = TextEditingController(text: valorActual);
    final resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Aceptar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (resultado != null && resultado.isNotEmpty) {
      onGuardar(resultado);
    }
  }

  Future<void> _editarNumero(
    String titulo,
    double valorActual,
    ValueChanged<double> onGuardar,
  ) async {
    final controller = TextEditingController(
      text: valorActual.toStringAsFixed(2),
    );
    final resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Aceptar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (resultado != null && resultado.isNotEmpty) {
      final parsed = double.tryParse(resultado);
      if (parsed != null) {
        onGuardar(parsed);
      }
    }
  }

  Future<void> _editarEntero(
    String titulo,
    int valorActual,
    ValueChanged<int> onGuardar,
  ) async {
    final controller = TextEditingController(text: valorActual.toString());
    final resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Aceptar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (resultado != null && resultado.isNotEmpty) {
      final parsed = int.tryParse(resultado);
      if (parsed != null) {
        onGuardar(parsed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Mi Perfil',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.black,
        ),
        backgroundColor: Colors.grey[100],
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi Perfil',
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
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.green,
                      child: Icon(Icons.person, size: 45, color: Colors.white),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nombreCompleto.isNotEmpty
                                ? _nombreCompleto
                                : 'Sin nombre',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            supabase.auth.currentUser?.email ?? '',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Métricas Corporales",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Toca para editar",
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildEditableItem(
                      Icons.person_outline,
                      "Nombre",
                      _nombreCompleto.isNotEmpty
                          ? _nombreCompleto
                          : 'Sin nombre',
                      () => _editarTexto(
                        "Editar Nombre",
                        _nombreCompleto,
                        (val) => setState(() => _nombreCompleto = val),
                      ),
                    ),
                    _buildEditableItem(
                      Icons.monitor_weight,
                      "Peso Actual",
                      "${_pesoKg.toStringAsFixed(1)} kg",
                      () => _editarNumero(
                        "Editar Peso (kg)",
                        _pesoKg,
                        (val) => setState(() => _pesoKg = val),
                      ),
                    ),
                    _buildEditableItem(
                      Icons.height,
                      "Estatura",
                      "${_estaturaM.toStringAsFixed(2)} m",
                      () => _editarNumero(
                        "Editar Estatura (m)",
                        _estaturaM,
                        (val) => setState(() => _estaturaM = val),
                      ),
                    ),
                    _buildEditableItem(
                      Icons.cake,
                      "Edad",
                      "$_edad años",
                      () => _editarEntero(
                        "Editar Edad",
                        _edad,
                        (val) => setState(() => _edad = val),
                      ),
                    ),
                    _buildEditableItem(
                      Icons.track_changes,
                      "Objetivo",
                      _objetivo,
                      () async {
                        final seleccion = await showDialog<String>(
                          context: context,
                          builder: (context) => SimpleDialog(
                            title: const Text("Selecciona tu objetivo"),
                            children: _opcionesObjetivo
                                .map(
                                  (opcion) => SimpleDialogOption(
                                    onPressed: () =>
                                        Navigator.pop(context, opcion),
                                    child: Text(
                                      opcion,
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        );
                        if (seleccion != null) {
                          setState(() => _objetivo = seleccion);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _guardarPerfil,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save, color: Colors.white),
                label: Text(
                  _isSaving ? "Guardando..." : "Guardar Cambios",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _cerrarSesion,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                "Cerrar Sesión",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableItem(
    IconData icon,
    String label,
    String value,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.grey[600]),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.edit, size: 16, color: Colors.grey[400]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
