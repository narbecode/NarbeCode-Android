import 'package:flutter/material.dart';
import '../main.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _fechaActiva = DateTime.now();
  List<dynamic> _comidasRegistradas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _leerComidas();
  }

  String _formatearFecha(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // --- READ ---
  Future<void> _leerComidas() async {
    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id;
      final data = await supabase
          .from('registro_comidas')
          .select()
          .eq('user_id', userId)
          .eq('fecha', _formatearFecha(_fechaActiva))
          .order('id', ascending: true);

      setState(() {
        _comidasRegistradas = data ?? [];
      });
    } catch (e) {
      _mostrarMensaje('Error al cargar datos', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- CREATE ---
  Future<void> _crearComida(
    String tipo,
    String desc,
    int kcal,
    num prot,
    num carb,
    num grasas,
  ) async {
    try {
      await supabase.from('registro_comidas').insert({
        'user_id': supabase.auth.currentUser!.id,
        'fecha': _formatearFecha(_fechaActiva),
        'comida_tipo': tipo,
        'descripcion': desc,
        'calorias': kcal,
        'proteinas_g': prot,
        'carbohidratos_g': carb,
        'grasas_g': grasas,
      });
      _mostrarMensaje('Comida registrada', Colors.green);
      _leerComidas();
    } catch (e) {
      _mostrarMensaje('Error al guardar', Colors.red);
    }
  }

  // --- UPDATE ---
  Future<void> _actualizarComida(
    int id,
    String tipo,
    String desc,
    int kcal,
    num prot,
    num carb,
    num grasas,
  ) async {
    try {
      await supabase
          .from('registro_comidas')
          .update({
            'comida_tipo': tipo,
            'descripcion': desc,
            'calorias': kcal,
            'proteinas_g': prot,
            'carbohidratos_g': carb,
            'grasas_g': grasas,
          })
          .eq('id', id);
      _mostrarMensaje('Comida actualizada', Colors.blue);
      _leerComidas();
    } catch (e) {
      _mostrarMensaje('Error al actualizar', Colors.red);
    }
  }

  // --- DELETE ---
  Future<void> _eliminarComida(int id) async {
    try {
      await supabase.from('registro_comidas').delete().eq('id', id);
      _mostrarMensaje('Comida eliminada', Colors.orange);
      _leerComidas();
    } catch (e) {
      _mostrarMensaje('Error al eliminar', Colors.red);
    }
  }

  void _mostrarMensaje(String msg, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
    }
  }

  void _abrirFormulario({Map<String, dynamic>? item}) {
    final isEditing = item != null;
    final descCtrl = TextEditingController(
      text: isEditing ? item['descripcion'] : '',
    );
    final kcalCtrl = TextEditingController(
      text: isEditing ? item['calorias'].toString() : '',
    );
    final protCtrl = TextEditingController(
      text: isEditing ? item['proteinas_g'].toString() : '0',
    );
    final carbCtrl = TextEditingController(
      text: isEditing ? item['carbohidratos_g'].toString() : '0',
    );
    final grasaCtrl = TextEditingController(
      text: isEditing ? item['grasas_g'].toString() : '0',
    );
    String tipoSeleccionado = isEditing ? item['comida_tipo'] : 'Desayuno';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Editar Comida' : 'Agregar Comida'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: tipoSeleccionado,
                items: ['Desayuno', 'Almuerzo', 'Snack', 'Cena']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) => tipoSeleccionado = val!,
                decoration: const InputDecoration(labelText: 'Tipo de comida'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción (Ej. Avena)',
                ),
              ),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Calorías (kcal)'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: protCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Prot (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: carbCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Carb (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: grasaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Grasa (g)'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final desc = descCtrl.text.trim();
              final kcal = int.tryParse(kcalCtrl.text) ?? 0;
              final prot = num.tryParse(protCtrl.text) ?? 0;
              final carb = num.tryParse(carbCtrl.text) ?? 0;
              final grasas = num.tryParse(grasaCtrl.text) ?? 0;

              if (desc.isNotEmpty) {
                if (isEditing) {
                  _actualizarComida(
                    item['id'],
                    tipoSeleccionado,
                    desc,
                    kcal,
                    prot,
                    carb,
                    grasas,
                  );
                } else {
                  _crearComida(
                    tipoSeleccionado,
                    desc,
                    kcal,
                    prot,
                    carb,
                    grasas,
                  );
                }
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          // Selector de Fecha
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, size: 20),
                  onPressed: () {
                    setState(
                      () => _fechaActiva = _fechaActiva.subtract(
                        const Duration(days: 1),
                      ),
                    );
                    _leerComidas();
                  },
                ),
                Text(
                  _formatearFecha(_fechaActiva),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 20),
                  onPressed: () {
                    setState(
                      () => _fechaActiva = _fechaActiva.add(
                        const Duration(days: 1),
                      ),
                    );
                    _leerComidas();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comidasRegistradas.isEmpty
                ? const Center(
                    child: Text(
                      'No hay alimentos registrados.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _comidasRegistradas.length,
                    itemBuilder: (context, index) {
                      final item = _comidasRegistradas[index];
                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 12),
                        color: Colors.white,
                        child: ListTile(
                          title: Text(
                            '${item['comida_tipo']} - ${item['descripcion']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${item['calorias']} kcal | P: ${item['proteinas_g']}g | C: ${item['carbohidratos_g']}g | G: ${item['grasas_g']}g',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                                onPressed: () => _abrirFormulario(item: item),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                onPressed: () => _eliminarComida(item['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
