import 'dart:io';
import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';
import 'package:glucopatch/data/food_database.dart';

class ImageRecognitionService {
  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Load the model
      _interpreter = await Interpreter.fromAsset(
        'assets/models/mobilenet_v1_1.0_224.tflite',
      );

      // Load labels
      final labelsData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelsData
          .split('\n')
          .where((label) => label.isNotEmpty)
          .toList();

      _isInitialized = true;
    } catch (e) {
      print('Error initializing TFLite model: $e');
      // Fallback: model not available, will use search-only mode
      _isInitialized = false;
    }
  }

  Future<List<String>> recognizeFood(File imageFile) async {
    if (!_isInitialized || _interpreter == null || _labels == null) {
      // Fallback to empty list if model not loaded
      return [];
    }

    try {
      // Read and decode image
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) return [];

      // Resize to 224x224 (MobileNet input size)
      final resizedImage = img.copyResize(image, width: 224, height: 224);

      // Convert to normalized float32 array
      final input = _imageToByteListFloat32(resizedImage);

      // Output buffer
      final output = List.filled(
        1 * _labels!.length,
        0.0,
      ).reshape([1, _labels!.length]);

      // Run inference
      _interpreter!.run(input, output);

      // Get top predictions
      final predictions = output[0] as List<double>;
      final topIndices = _getTopKIndices(predictions, 5);

      // Filter for food-related labels and match with our database
      List<String> detectedFoods = [];
      for (int idx in topIndices) {
        final label = _labels![idx].toLowerCase();
        // Check if this label matches any food in our database
        if (FoodDatabase.findFood(label) != null) {
          detectedFoods.add(label);
        }
      }

      return detectedFoods;
    } catch (e) {
      print('Error during image recognition: $e');
      return [];
    }
  }

  Uint8List _imageToByteListFloat32(img.Image image) {
    final convertedBytes = Float32List(1 * 224 * 224 * 3);
    final buffer = Float32List.view(convertedBytes.buffer);
    int pixelIndex = 0;

    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixel = image.getPixel(x, y);
        // Normalize to [-1, 1] for MobileNet
        buffer[pixelIndex++] = (pixel.r / 127.5) - 1.0;
        buffer[pixelIndex++] = (pixel.g / 127.5) - 1.0;
        buffer[pixelIndex++] = (pixel.b / 127.5) - 1.0;
      }
    }

    return convertedBytes.buffer.asUint8List();
  }

  List<int> _getTopKIndices(List<double> scores, int k) {
    final indexed = List.generate(
      scores.length,
      (i) => {'index': i, 'score': scores[i]},
    );
    indexed.sort(
      (a, b) => (b['score'] as double).compareTo(a['score'] as double),
    );
    return indexed.take(k).map((e) => e['index'] as int).toList();
  }

  void dispose() {
    _interpreter?.close();
    _isInitialized = false;
  }
}
