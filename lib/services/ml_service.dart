import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../models/prediction_result.dart';

class MLService {
  static Interpreter? _interpreter;
  static Map<int, String>? _labels;

  // Inisialisasi model
  static Future<bool> initialize() async {
    try {
      // Load model
      _interpreter = await Interpreter.fromAsset('model/skin_cancer_model.tflite');
     

      // Load labels
      final labelsData = await rootBundle.loadString('assets/model/skin_cancer_labels.json');
      final labelsMap = json.decode(labelsData) as Map<String, dynamic>;
      _labels = labelsMap.map((key, value) => MapEntry(int.parse(key), value.toString()));
     

      return true;
    } catch (e) {
      print('Error initializing ML model: $e');
      return false;
    }
  }

  // Preprocess gambar
  static Float32List _preprocessImage(File imageFile) {
    // Read dan decode gambar
    final imageBytes = imageFile.readAsBytesSync();
    img.Image? image = img.decodeImage(imageBytes);
    
    if (image == null) {
      throw Exception('Failed to decode image');
    }

    // Resize ke 224x224
    img.Image resized = img.copyResize(image, width: 224, height: 224);

    // Convert ke Float32List dengan normalisasi [0,1]
    Float32List input = Float32List(1 * 224 * 224 * 3);
    int index = 0;
    
    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixel = resized.getPixel(x, y);
        input[index++] = pixel.r / 255.0;   // R
        input[index++] = pixel.g / 255.0; // G
        input[index++] = pixel.b / 255.0;  // B
      }
    }

    return input;
  }

  // Prediksi gambar
  static Future<PredictionResult?> predictImage(File imageFile) async {
    if (_interpreter == null || _labels == null) {
      print('Model not initialized');
      return null;
    }

    try {
      // Preprocess gambar
      Float32List input = _preprocessImage(imageFile);

      // Reshape input untuk model (batch_size=1, height=224, width=224, channels=3)
      var inputTensor = input.reshape([1, 224, 224, 3]);

      // Output tensor (batch_size=1, num_classes=7)
      var outputTensor = List.filled(1 * 7, 0.0).reshape([1, 7]);

      // Jalankan inferensi
      _interpreter!.run(inputTensor, outputTensor);

      // Dapatkan prediksi
      List<double> predictions = outputTensor[0].cast<double>();
      
      // Cari kelas dengan confidence tertinggi
      int maxIndex = 0;
      double maxConfidence = predictions[0];
      
      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxConfidence) {
          maxConfidence = predictions[i];
          maxIndex = i;
        }
      }

      // Buat map semua prediksi
      Map<String, double> allPredictions = {};
      for (int i = 0; i < predictions.length; i++) {
        if (_labels!.containsKey(i)) {
          allPredictions[_labels![i]!] = predictions[i];
        }
      }

      // Return hasil prediksi
      return PredictionResult(
        className: _labels![maxIndex] ?? 'unknown',
        confidence: maxConfidence,
        allPredictions: allPredictions,
      );

    } catch (e) {
      print('Error during prediction: $e');
      return null;
    }
  }

  // Cleanup
  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}