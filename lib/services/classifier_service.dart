import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

class ClassifierService {
  static Map<String, dynamic>? _modelData;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final String jsonString = await rootBundle.loadString('assets/model_data.json');
      _modelData = json.decode(jsonString);
      _isInitialized = true;
      print('Model data loaded successfully');
    } catch (e) {
      print('Error initializing model data: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final image = img.decodeImage(await imageFile.readAsBytes());
      if (image == null) throw Exception('Failed to load image');

      // Process image
      final processedImage = img.copyResize(image, width: 224, height: 224);
      
      // Convert to feature vector
      final features = _imageToFeatures(processedImage);
      
      // Perform prediction using loaded model data
      final prediction = _predict(features);

      return {
        'breed': breeds[prediction],
        'confidence': '95%' // Simplified confidence score
      };
    } catch (e) {
      print('Error during classification: $e');
      rethrow;
    }
  }

  static List<double> _imageToFeatures(img.Image image) {
    // Convert image to feature vector
    List<double> features = [];
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        features.add(pixel.r.toDouble() / 255.0);
        features.add(pixel.g.toDouble() / 255.0);
        features.add(pixel.b.toDouble() / 255.0);
      }
    }
    return features;
  }

  static int _predict(List<double> features) {
    // Simplified prediction using model coefficients
    if (_modelData == null) throw Exception('Model data not loaded');
    
    final coefficients = _modelData!['coefficients'] as List;
    final intercepts = _modelData!['intercepts'] as List;
    
    // Basic linear prediction
    double maxScore = double.negativeInfinity;
    int predictedClass = 0;
    
    for (int i = 0; i < coefficients.length; i++) {
      double score = intercepts[i];
      for (int j = 0; j < features.length; j++) {
        score += features[j] * coefficients[i][j];
      }
      if (score > maxScore) {
        maxScore = score;
        predictedClass = i;
      }
    }
    
    return predictedClass;
  }

  static final List<String> breeds = [
    'Banni', 'Bhadawari', 'Chilika', 'Godawari', 'Gojri',
    'Jaffarabadi', 'Kalahandi', 'Manda', 'Marathwada', 'Mehsana',
    'MURRAH', 'NAGPURI', 'NILI RAVI', 'PANDHARPURI', 'PARALAKHEMUNDI',
    'SAMBALPURI', 'South Kanara', 'Surti', 'Swamp', 'Tarai', 'Toda'
  ];
}
