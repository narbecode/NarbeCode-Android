import 'package:flutter/material.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import '../services/ai_nutrition_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _fechaActiva = DateTime.now();
  List<dynamic> _comidasRegistradas = [];
  bool _isLoading = true;

  final List<String> _categoriasDisponibles = [
    'Desayuno',
    'Almuerzo',
    'Snack',
    'Cena',
    'Bebida',
    'Fruta',
  ];

  @override
  void initState() {
    super.initState();
    _readComidas();
  }

  String _formatearFecha(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _readComidas() async {
    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id;
      final data = await supabase
          .from('registro_comidas')
          .select()
          .eq('user_id', userId)
          .eq('fecha', _formatearFecha(_fechaActiva))
          .order('id', ascending: true);

      setState(() => _comidasRegistradas = data ?? []);
    } catch (e) {
      _mostrarMensaje(
        'Error al cargar datos de la fecha seleccionada',
        Colors.red,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
      _mostrarMensaje('Registrado exitosamente', Colors.green);
      _readComidas();
    } catch (e) {
      _mostrarMensaje('Error al guardar en la nube', Colors.red);
    }
  }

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
      _mostrarMensaje('Registro actualizado', Colors.blue);
      _readComidas();
    } catch (e) {
      _mostrarMensaje('Error al actualizar', Colors.red);
    }
  }

  Future<void> _eliminarComida(int id) async {
    try {
      await supabase.from('registro_comidas').delete().eq('id', id);
      _mostrarMensaje('Registro eliminado', Colors.orange);
      _readComidas();
    } catch (e) {
      _mostrarMensaje('Error al eliminar', Colors.red);
    }
  }

  void _mostrarMensaje(String msg, Color color) {
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  Future<void> _procesarConIA({bool usarCamara = false}) async {
    Navigator.pop(context);

    XFile? imagenBase;
    String? textoBase;

    if (usarCamara) {
      final picker = ImagePicker();
      imagenBase = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (imagenBase == null) return;
    } else {
      final ctrl = TextEditingController();
      textoBase = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Qué comiste o bebiste?'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Ej. Una botella de chicha morada o una manzana',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text(
                'Analizar',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
      if (textoBase == null || textoBase.trim().isEmpty) return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.green),
            SizedBox(height: 16),
            Text(
              'La IA está analizando los nutrientes...',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    final resultadoIA = await AINutritionService.analyzeFood(
      image: imagenBase,
      textPrompt: textoBase,
    );

    if (mounted) Navigator.pop(context);

    if (resultadoIA != null) {
      if (resultadoIA['exito'] == true) {
        _abrirFormulario(itemIA: resultadoIA);
      } else {
        _mostrarMensaje(
          resultadoIA['mensaje'] ?? 'No logré identificar elementos aquí.',
          Colors.orange,
        );
      }
    } else {
      _mostrarMensaje(
        'La IA no pudo procesar la solicitud. Intenta de nuevo.',
        Colors.red,
      );
    }
  }

  void _mostrarOpcionesDeIngreso() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                'Registrar Alimento / Bebida',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.purple),
              title: const Text(
                'IA: Escanear con Cámara',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'La IA estimará calorías y macros visualmente',
              ),
              onTap: () => _procesarConIA(usarCamara: true),
            ),
            ListTile(
              leading: const Icon(Icons.psychology, color: Colors.blue),
              title: const Text(
                'IA: Describir por Texto',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'Ej: "Tomé un vaso de Inka Kola" o "comí un mango"',
              ),
              onTap: () => _procesarConIA(usarCamara: false),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.green),
              title: const Text('Ingreso Manual'),
              subtitle: const Text('Ingresar calorías y macros a mano'),
              onTap: () {
                Navigator.pop(context);
                _abrirFormulario();
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _abrirFormulario({
    Map<String, dynamic>? item,
    Map<String, dynamic>? itemIA,
  }) {
    final isEditing = item != null;

    final descCtrl = TextEditingController(
      text: itemIA?['descripcion'] ?? (isEditing ? item['descripcion'] : ''),
    );
    final kcalCtrl = TextEditingController(
      text:
          itemIA?['calorias']?.toString() ??
          (isEditing ? item['calorias'].toString() : ''),
    );
    final protCtrl = TextEditingController(
      text:
          itemIA?['proteinas_g']?.toString() ??
          (isEditing ? item['proteinas_g'].toString() : '0'),
    );
    final carbCtrl = TextEditingController(
      text:
          itemIA?['carbohidratos_g']?.toString() ??
          (isEditing ? item['carbohidratos_g'].toString() : '0'),
    );
    final grasaCtrl = TextEditingController(
      text:
          itemIA?['grasas_g']?.toString() ??
          (isEditing ? item['grasas_g'].toString() : '0'),
    );
    String tipoSeleccionado =
        itemIA?['comida_tipo'] ??
        (isEditing ? item['comida_tipo'] : 'Desayuno');

    if (!_categoriasDisponibles.contains(tipoSeleccionado)) {
      tipoSeleccionado = 'Desayuno';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isEditing
              ? 'Editar Registro'
              : (itemIA != null
                    ? 'Confirma los datos (IA)'
                    : 'Agregar Registro'),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (itemIA != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.purple),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.purple, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'La IA clasificó y calculó este elemento con precisión.',
                          style: TextStyle(color: Colors.purple, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              DropdownButtonFormField<String>(
                value: tipoSeleccionado,
                items: _categoriasDisponibles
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
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calorías (Calorias)',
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
        onPressed: _mostrarOpcionesDeIngreso,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add_a_photo, color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 12),
            child: EasyDateTimeLine(
              initialDate: _fechaActiva,
              onDateChange: (selectedDate) {
                setState(() => _fechaActiva = selectedDate);
                _readComidas();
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

                      // Mapeo dinámico de íconos de categorías (Nuevos añadidos)
                      IconData foodIcon = Icons.fastfood;
                      if (item['comida_tipo'] == 'Desayuno')
                        foodIcon = Icons.wb_twilight;
                      if (item['comida_tipo'] == 'Almuerzo')
                        foodIcon = Icons.wb_sunny;
                      if (item['comida_tipo'] == 'Cena')
                        foodIcon = Icons.dark_mode;
                      if (item['comida_tipo'] == 'Snack')
                        foodIcon = Icons.cookie;
                      if (item['comida_tipo'] == 'Bebida')
                        foodIcon = Icons.local_drink; // <-- ICONO DE BEBIDA
                      if (item['comida_tipo'] == 'Fruta')
                        foodIcon = Icons.apple; // <-- ICONO DE FRUTA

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
                                '${item['calorias']} Calorias',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.green,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'editar')
                                    _abrirFormulario(item: item);
                                  else if (value == 'eliminar')
                                    _eliminarComida(item['id']);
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
