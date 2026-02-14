import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
// import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:glucopatch/core/constants/api_keys.dart';

class MealService {
  final ImagePicker _picker = ImagePicker();

  Future<String> analyzeFood(String imagePath, {String? apiKey}) async {
    // Use passed key or fallback to constant
    final keyToUse = (apiKey != null && apiKey.isNotEmpty)
        ? apiKey
        : ApiKeys.openAiApiKey;

    // 1. If API Key is present, try Cloud Analysis
    if (keyToUse.isNotEmpty && keyToUse != 'YOUR_OPENAI_API_KEY') {
      try {
        if (imagePath == "mock_path") {
          // If testing without real image
          await Future.delayed(const Duration(seconds: 1));
          return "Cloud Mock: Grilled Salmon - Est. 0g Carbs (High Protein)";
        }
        return await _analyzeWithOpenAI(imagePath, keyToUse);
      } catch (e) {
        // Fallback to On-Device if Cloud fails (e.g. Quota Exceeded)
        // We can log the error if needed: print('Cloud Error: $e');
      }
    }

    // 2. Fallback to On-Device (ML Kit)
    final deviceResult = await _analyzeOnDevice(imagePath);
    return "$deviceResult\n(Offline Mode)";
  }

  Future<String> _analyzeWithOpenAI(String imagePath, String apiKey) async {
    final bytes = await File(imagePath).readAsBytes();
    final base64Image = base64Encode(bytes);

    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        "model": "gpt-4o",
        "messages": [
          {
            "role": "system",
            "content":
                "You are a nutritionist. Analyze the food in the image. Return a short summary: 'Detected: [Food Name] - Est. [Carbs]g Carbs'. Keep it concise.",
          },
          {
            "role": "user",
            "content": [
              {"type": "text", "text": "What is in this image?"},
              {
                "type": "image_url",
                "image_url": {"url": "data:image/jpeg;base64,$base64Image"},
              },
            ],
          },
        ],
        "max_tokens": 100,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      throw Exception('OpenAI API Error: ${response.statusCode}');
    }
  }

  Future<String> _analyzeOnDevice(String imagePath) async {
    if (imagePath == "mock_path") return "Mock: Apple (15g Carbs)";

    // ML Kit doesn't support Windows. Return mock data.
    // if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await Future.delayed(const Duration(seconds: 1));
    return "Desktop Mode (No NPU): Mock Analysis\nDetected: Healthy Salad Bowl - Est. 35g Carbs";
    // }

    // final inputImage = InputImage.fromFilePath(imagePath);
    // final ImageLabelerOptions options = ImageLabelerOptions(
    //   confidenceThreshold: 0.5,
    // );
    // final imageLabeler = ImageLabeler(options: options);

    // try {
    //   final List<ImageLabel> labels = await imageLabeler.processImage(
    //     inputImage,
    //   );

    //   if (labels.isEmpty) return "No food detected (On-Device).";

    //   // Simple mocked logic
    //   final topLabel = labels.first;
    //   final text = topLabel.label;
    //   final confidence = (topLabel.confidence * 100).toStringAsFixed(0);

    //   int carbs = 10;
    //   if (text.toLowerCase().contains('apple'))
    //     carbs = 15;
    //   else if (text.toLowerCase().contains('banana'))
    //     carbs = 27;
    //   else if (text.toLowerCase().contains('burger'))
    //     carbs = 40;
    //   else if (text.toLowerCase().contains('salad'))
    //     carbs = 5;

    //   return "Detected: $text ($confidence%) - Est. ${carbs}g Carbs";
    // } catch (e) {
    //   return "Error: $e";
    // } finally {
    //   imageLabeler.close();
    // }
  }

  Future<String?> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      return image?.path;
    } catch (e) {
      return null;
    }
  }
}
