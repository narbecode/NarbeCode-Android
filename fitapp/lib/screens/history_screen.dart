import 'package:flutter/material.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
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

  // Formatea la fecha para que coincida exactamente con la de la base de datos (YYYY-MM-DD)
  String _formatearFecha(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // ==================== READ (LEER DE LA NUBE) ====================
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
      _mostrarMensaje(
        'Error al cargar datos de la fecha seleccionada',
        Colors.red,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ==================== CREATE ====================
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
      _mostrarMensaje('Comida registrada exitosamente', Colors.green);
      _leerComidas();
    } catch (e) {
      _mostrarMensaje('Error al guardar en la nube', Colors.red);
    }
  }

  // ==================== UPDATE ====================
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

  // ==================== DELETE ====================
  Future<void> _eliminarComida(int id) async {
    try {
      await supabase.from('registro_comidas').delete().eq('id', id);
      _mostrarMensaje('Registro eliminado', Colors.orange);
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

  // ==================== FORMULARIO CRUD ====================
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
        title: Text(isEditing ? 'Editar Ingesta' : 'Agregar Ingesta'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Descripción (Ej. Avena cocida)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calorías (kcal)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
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
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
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
          // ==================== CALENDARIO INTERACTIVO ====================
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 12),
            child: EasyDateTimeLine(
              initialDate: _fechaActiva,
              onDateChange: (selectedDate) {
                // Al deslizar y tocar otro día, actualizamos la variable y llamamos a la base de datos
                setState(() {
                  _fechaActiva = selectedDate;
                });
                _leerComidas();
              },
              headerProps: const EasyHeaderProps(
                monthPickerType: MonthPickerType.switcher,
                dateFormatter: DateFormatter.fullDateDMY(),
              ),
              dayProps: const EasyDayProps(
                dayStructure: DayStructure.dayStrDayNum,
                activeDayStyle: DayStyle(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.greenAccent, Colors.green],
                    ),
                  ),
                ),
                inactiveDayStyle: DayStyle(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    color: Color(0xFFF5F5F5),
                  ),
                ),
              ),
            ),
          ),

          // ==================== LISTA DINÁMICA DE COMIDAS ====================
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  )
                : _comidasRegistradas.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Sin registros para este día.',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _comidasRegistradas.length,
                    itemBuilder: (context, index) {
                      final item = _comidasRegistradas[index];

                      // Icono según el tipo de comida
                      IconData foodIcon = Icons.fastfood;
                      if (item['comida_tipo'] == 'Desayuno')
                        foodIcon = Icons.wb_twilight;
                      if (item['comida_tipo'] == 'Almuerzo')
                        foodIcon = Icons.wb_sunny;
                      if (item['comida_tipo'] == 'Cena')
                        foodIcon = Icons.dark_mode;
                      if (item['comida_tipo'] == 'Snack')
                        foodIcon = Icons.apple;

                      return Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        color: Colors.white,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: Colors.green[50],
                            child: Icon(foodIcon, color: Colors.green),
                          ),
                          title: Text(
                            '${item['comida_tipo']} - ${item['descripcion']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'P: ${item['proteinas_g']}g • C: ${item['carbohidratos_g']}g • G: ${item['grasas_g']}g',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${item['calorias']} kcal',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.green,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'editar') {
                                    _abrirFormulario(item: item);
                                  } else if (value == 'eliminar') {
                                    _eliminarComida(item['id']);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'editar',
                                    child: Text('Editar'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'eliminar',
                                    child: Text(
                                      'Eliminar',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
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
