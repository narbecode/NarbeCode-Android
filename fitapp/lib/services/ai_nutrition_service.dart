import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AINutritionService {
  // 1. LLAVE DE GEMINI
  static const String _geminiApiKey =
      'AQ.Ab8RN6LiJtdUB7X87ZexaYC0NYZQUYFvO2BWYWdN6_xDR4NpFw';

  // 2. LLAVE DE LA API MUNDIAL (API-Ninjas)
  static const String _nutritionApiKey =
      'ltYmCY3HzBwULjrR2eAu141sQXUvAZXnl98jPtop';

  // Fuerza cualquier dato rebelde a convertirse en un número matemático
  static num _parseNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString()) ?? 0;
  }

  static Future<Map<String, dynamic>?> analyzeFood({
    String? textPrompt,
    XFile? image,
  }) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _geminiApiKey,
      );

      // ==========================================================
      // PROMPT MAESTRO ACTUALIZADO CON BEBIDAS Y FRUTAS
      // ==========================================================
      const String prompt = '''
      Eres el orquestador híbrido de inteligencia nutricional de FitApp, un experto en gastronomía peruana y mundial.
      Analiza la imagen o texto ingresado y genera los valores nutricionales estimados.
      
      REGLA 1 (FILTRO): Si el usuario ingresa algo que NO ES COMIDA NI BEBIDA, debes devolver "exito": false y un mensaje amigable.

      REGLA 2 (CATEGORIZACIÓN PERFECTA): Asigna obligatoriamente uno de estos 6 valores exactos a "comida_tipo" dependiendo de la naturaleza del elemento:
      "Desayuno", "Almuerzo", "Cena", "Snack", "Bebida", o "Fruta".
      - Si es un líquido (ej. Gaseosa Inka Kola, agua, jugo de naranja, cerveza, café, batido), clasifícalo estrictamente como "Bebida".
      - Si es una fruta entera o picada sola (ej. plátano, una manzana, mandarina), clasifícalo estrictamente como "Fruta".

      REGLA 3 (EL ENRUTADOR INTELIGENTE): 
      - Si el alimento es un PLATO PREPARADO (ej. Arroz a la cubana) o un PRODUCTO INDUSTRIAL/EMPAQUETADO LOCAL (ej. Gaseosa, Galletas), TÚ eres el experto. Calcula los macros con tu conocimiento, pon "requiere_validacion_api": false y deja "query_api" vacío.
      - SOLO pon "requiere_validacion_api": true si el usuario ingresa INGREDIENTES CRUDOS o SUELTOS (ej. "100g de pechuga de pollo", "100g de avena") y proporciona la "query_api" en INGLÉS.

      REGLA ESTRICTA: Tu respuesta debe ser ÚNICA y EXCLUSIVAMENTE un objeto JSON válido, sin markdown.
      Estructura exacta:
      {
        "exito": true, 
        "mensaje": "Mensaje amigable (solo si exito es false)",
        "comida_tipo": "Bebida",
        "descripcion_espanol": "Nombre claro del elemento en español (Ej. Gaseosa Coca-Cola Personal)",
        "calorias_estimadas": 140,
        "proteinas_estimadas": 0.0,
        "carbohidratos_estimados": 35.0,
        "grasas_estimadas": 0.0,
        "requiere_validacion_api": false,
        "query_api": ""
      }
      ''';

      GenerateContentResponse response;
      if (image != null) {
        final bytes = await image.readAsBytes();
        response = await model.generateContent([
          Content.multi([TextPart(prompt), DataPart('image/jpeg', bytes)]),
        ]);
      } else {
        response = await model.generateContent([
          Content.text('$prompt\n\nUsuario dice: $textPrompt'),
        ]);
      }

      final cleanJson = (response.text ?? '')
          .replaceAll(RegExp(r'```json|```'), '')
          .trim();
      final aiData = jsonDecode(cleanJson);

      if (aiData['exito'] == false) {
        return aiData;
      }

      if (aiData['requiere_validacion_api'] == false ||
          aiData['query_api'] == null ||
          aiData['query_api'].toString().isEmpty) {
        debugPrint("🤖 Gemini procesa internamente el elemento.");
        return _formatearRespuesta(
          aiData,
          _parseNum(aiData['calorias_estimadas']),
          _parseNum(aiData['proteinas_estimadas']),
          _parseNum(aiData['carbohidratos_estimados']),
          _parseNum(aiData['grasas_estimadas']),
        );
      }

      debugPrint(
        "🔍 Ingredientes simples detectados. Validando con API Ninjas...",
      );
      final String queryApi = aiData['query_api'];
      final url = Uri.https('api.api-ninjas.com', '/v1/nutrition', {
        'query': queryApi,
      });

      final apiResponse = await http.get(
        url,
        headers: {'X-Api-Key': _nutritionApiKey},
      );

      if (apiResponse.statusCode == 200) {
        final List<dynamic> nutritionData = jsonDecode(apiResponse.body);

        if (nutritionData.isEmpty) {
          return _formatearRespuesta(
            aiData,
            _parseNum(aiData['calorias_estimadas']),
            _parseNum(aiData['proteinas_estimadas']),
            _parseNum(aiData['carbohidratos_estimados']),
            _parseNum(aiData['grasas_estimadas']),
          );
        }

        double totalKcal = 0, totalProt = 0, totalCarbs = 0, totalFats = 0;
        for (var item in nutritionData) {
          totalKcal += _parseNum(item['calories']);
          totalProt += _parseNum(item['protein_g']);
          totalCarbs += _parseNum(item['carbohydrates_total_g']);
          totalFats += _parseNum(item['fat_total_g']);
        }

        return _formatearRespuesta(
          aiData,
          totalKcal.round(),
          totalProt,
          totalCarbs,
          totalFats,
        );
      } else {
        return _formatearRespuesta(
          aiData,
          _parseNum(aiData['calorias_estimadas']),
          _parseNum(aiData['proteinas_estimadas']),
          _parseNum(aiData['carbohidratos_estimados']),
          _parseNum(aiData['grasas_estimadas']),
        );
      }
    } catch (e) {
      debugPrint("Error en Motor IA: $e");
      return {
        "exito": false,
        "mensaje": "Error de conexión con los servidores.",
      };
    }
  }

  static Map<String, dynamic> _formatearRespuesta(
    Map<String, dynamic> baseData,
    num kcal,
    num prot,
    num carb,
    num fat,
  ) {
    return {
      "exito": true,
      "comida_tipo": baseData['comida_tipo'],
      "descripcion": baseData['descripcion_espanol'],
      "calorias": kcal,
      "proteinas_g": double.parse(prot.toStringAsFixed(1)),
      "carbohidratos_g": double.parse(carb.toStringAsFixed(1)),
      "grasas_g": double.parse(fat.toStringAsFixed(1)),
    };
  }
}
