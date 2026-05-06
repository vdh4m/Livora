import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/design_concept.dart';
import '../models/design_models.dart';

abstract class AIDesignRemoteDataSource {
  Future<List<DesignConceptModel>> generateDesigns({
    required String imagePath,
    required DesignStyle preferredStyle,
    required double maxBudget,
  });
}

class AIDesignRemoteDataSourceImpl implements AIDesignRemoteDataSource {
  final Dio _dio;

  AIDesignRemoteDataSourceImpl(this._dio);

  @override
  Future<List<DesignConceptModel>> generateDesigns({
    required String imagePath,
    required DesignStyle preferredStyle,
    required double maxBudget,
  }) async {
    // 1. Read image and encode to base64
    final imageFile = File(imagePath);
    if (!await imageFile.exists()) {
      throw const ServerException(message: 'Room image not found.');
    }
    final imageBytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(imageBytes);
    final ext = imagePath.split('.').last.toLowerCase();
    final mimeType = ext == 'png' ? 'image/png' : 'image/jpeg';

    // 2. Build the prompt
    final prompt = _buildPrompt(
      style: preferredStyle.label,
      budget: maxBudget,
    );

    // 3. Call OpenAI Vision API
    try {
      final response = await _dio.post(
        '${ApiConstants.openAiBaseUrl}/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${ApiConstants.openAiApiKey}',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(seconds: 60),
        ),
        data: {
          'model': ApiConstants.openAiModel,
          'max_tokens': 2500,
          'response_format': {'type': 'json_object'},
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:$mimeType;base64,$base64Image',
                    'detail': 'high',
                  },
                },
                {
                  'type': 'text',
                  'text': prompt,
                },
              ],
            },
          ],
        },
      );

      // 4. Parse the response
      final data = response.data as Map<String, dynamic>;
      final content =
          data['choices'][0]['message']['content'] as String;
      final jsonResponse = jsonDecode(content) as Map<String, dynamic>;

      final roomType =
          jsonResponse['room_type'] as String? ?? 'room';
      final rawConcepts =
          jsonResponse['concepts'] as List<dynamic>? ?? [];

      final concepts = rawConcepts.asMap().entries.map((e) {
        return DesignConceptModel.fromJson(
          e.value as Map<String, dynamic>,
          e.key,
          roomType,
        );
      }).toList();

      if (concepts.isEmpty) {
        throw const ServerException(
            message: 'No design concepts were generated.');
      }

      return concepts;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401) {
        throw const ServerException(
            message: 'Invalid OpenAI API key. Check your configuration.');
      }
      if (status == 429) {
        throw const ServerException(
            message: 'Too many requests. Please wait a moment and try again.');
      }
      throw ServerException(
          message: e.response?.data?['error']?['message'] as String? ??
              'AI generation failed. Please try again.');
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: 'AI generation failed: $e');
    }
  }

  String _buildPrompt({required String style, required double budget}) {
    final budgetFormatted = budget.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );

    return '''
You are a professional interior designer specializing in Egyptian homes.
Analyze this room image and generate exactly 3 complete interior design concepts.

User preferences:
- Preferred style: $style
- Maximum budget: $budgetFormatted EGP

Rules:
- Generate exactly 3 concepts: one matching the preferred style, one adjacent style, one contrast
- Each concept must have 4-6 furniture/decor items
- Prices must be realistic for the Egyptian market (IKEA and Homzmart prices)
- Total price of each concept must NOT exceed $budgetFormatted EGP
- Product positions (x, y) are relative coordinates (0.0 to 1.0) based on where the item would appear in this specific room image
- Respond ONLY with valid JSON, no explanation text

Return this EXACT JSON structure:
{
  "room_type": "living room",
  "room_description": "brief description of current room",
  "concepts": [
    {
      "id": "concept_1",
      "title": "Design title",
      "style": "modern",
      "description": "2-sentence description of this design concept",
      "color_palette": ["#HEX1", "#HEX2", "#HEX3"],
      "products": [
        {
          "name": "Product name",
          "category": "Sofas",
          "store": "IKEA",
          "price": 18500,
          "description": "Brief product description",
          "position": {"x": 0.45, "y": 0.60}
        }
      ],
      "total_price": 45000
    }
  ]
}

Valid styles: modern, scandinavian, bohemian, classic, industrial
Valid categories: Sofas, Chairs, Tables, Storage, Lighting, Rugs, Decor, Beds
Valid stores: IKEA, Homzmart
''';
  }
}
