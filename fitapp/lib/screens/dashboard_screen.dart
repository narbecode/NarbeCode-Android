import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/calorie_circle.dart';
import '../widgets/macro_progress.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _metaCalorias = 2000;
  int _consumidasCalorias = 0;
  double _protConsumidas = 0;
  double _carbConsumidas = 0;
  double _grasaConsumidas = 0;

  // Metas fijas estándar de macros
  final double _metaProt = 150.0;
  final double _metaCarb = 250.0;
  final double _metaGrasa = 65.0;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _calcularProgresoDiario();
  }

  String _fechaHoy() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _calcularProgresoDiario() async {
    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id;

      // 1. Obtener objetivo del perfil
      final perfil = await supabase
          .from('perfiles')
          .select('objetivo')
          .eq('id', userId)
          .maybeSingle();

      if (perfil != null) {
        final obj = perfil['objetivo'];
        if (obj == 'Perder peso') {
          _metaCalorias = 1600;
        } else if (obj == 'Ganar masa muscular') {
          _metaCalorias = 2500;
        } else {
          _metaCalorias = 2000;
        }
      }

      // 2. Sumar ingestas de hoy
      final data = await supabase
          .from('registro_comidas')
          .select('calorias, proteinas_g, carbohidratos_g, grasas_g')
          .eq('user_id', userId)
          .eq('fecha', _fechaHoy());

      int sumaKcal = 0;
      double sumP = 0, sumC = 0, sumG = 0;

      for (var item in data) {
        sumaKcal += (item['calorias'] as num).toInt();
        sumP += (item['proteinas_g'] as num).toDouble();
        sumC += (item['carbohidratos_g'] as num).toDouble();
        sumG += (item['grasas_g'] as num).toDouble();
      }

      setState(() {
        _consumidasCalorias = sumaKcal;
        _protConsumidas = sumP;
        _carbConsumidas = sumC;
        _grasaConsumidas = sumG;
      });
    } catch (e) {
      debugPrint("Error Dashboard: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    int restantesCalorias = _metaCalorias - _consumidasCalorias;
    if (restantesCalorias < 0) restantesCalorias = 0;

    double porcentajeKcal = _consumidasCalorias / _metaCalorias;
    if (porcentajeKcal > 1.0) porcentajeKcal = 1.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi Progreso Diario',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.green),
            onPressed: _calcularProgresoDiario,
          ),
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                          CalorieCircle(
                            restantes: restantesCalorias,
                            porcentaje: porcentajeKcal,
                          ),
                          const SizedBox(height: 20),
                          // AQUÍ ESTÁ LA MAGIA DE EXPANDED PARA EVITAR EL DESBORDAMIENTO
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Meta: $_metaCalorias Calorías',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Consumidas: $_consumidasCalorias Calorías',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.orange,
                                  ),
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
                        children: [
                          const Text(
                            'Macronutrientes del Día',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          MacroProgress(
                            name: 'Proteínas',
                            progress: (_protConsumidas / _metaProt).clamp(
                              0.0,
                              1.0,
                            ),
                            detail:
                                '${_protConsumidas.toInt()}g / ${_metaProt.toInt()}g',
                            color: Colors.red,
                          ),
                          MacroProgress(
                            name: 'Carbohidratos',
                            progress: (_carbConsumidas / _metaCarb).clamp(
                              0.0,
                              1.0,
                            ),
                            detail:
                                '${_carbConsumidas.toInt()}g / ${_metaCarb.toInt()}g',
                            color: Colors.blue,
                          ),
                          MacroProgress(
                            name: 'Grasas',
                            progress: (_grasaConsumidas / _metaGrasa).clamp(
                              0.0,
                              1.0,
                            ),
                            detail:
                                '${_grasaConsumidas.toInt()}g / ${_metaGrasa.toInt()}g',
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
