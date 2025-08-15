import 'dart:io';
import 'package:flutter/material.dart';
import '../models/prediction_result.dart';

class ResultScreen extends StatelessWidget {
  final File image;
  final PredictionResult result;

  const ResultScreen({
    Key? key,
    required this.image,
    required this.result,
  }) : super(key: key);

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case 'TINGGI':
        return Colors.red;
      case 'SEDANG':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hasil Analisis'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gambar yang dianalisis
            Container(
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  image,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            SizedBox(height: 24),

            // Hasil prediksi utama
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.medical_services,
                          color: Colors.teal,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Hasil Prediksi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Divider(),
                    
                    // Kelas dan confidence
                    Text(
                      'Prediksi: ${result.className.toUpperCase()}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    
                    Text(
                      'Deskripsi:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      result.classDescription,
                      style: TextStyle(
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 12),
                    
                    // Confidence bar
                    Text(
                      'Tingkat Kepercayaan: ${(result.confidence * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: result.confidence,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        result.confidence > 0.7 ? Colors.green : 
                        result.confidence > 0.5 ? Colors.orange : Colors.red,
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Risk level
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _getRiskColor(result.riskLevel).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getRiskColor(result.riskLevel),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            result.riskLevel == 'TINGGI' ? Icons.warning :
                            result.riskLevel == 'SEDANG' ? Icons.info : Icons.check_circle,
                            color: _getRiskColor(result.riskLevel),
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Risiko: ${result.riskLevel}',
                            style: TextStyle(
                              color: _getRiskColor(result.riskLevel),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Detail semua prediksi
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detail Semua Prediksi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    ...result.allPredictions.entries.map((entry) {
                      double percentage = entry.value * 100;
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key.toUpperCase(),
                                  style: TextStyle(
                                    fontWeight: entry.key == result.className 
                                        ? FontWeight.bold 
                                        : FontWeight.normal,
                                  ),
                                ),
                                Text(
                                  '${percentage.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: entry.key == result.className 
                                        ? FontWeight.bold 
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: entry.value,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                entry.key == result.className 
                                    ? Colors.teal 
                                    : Colors.grey[400]!,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Rekomendasi
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'Rekomendasi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(_getRecommendation()),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Tombol aksi
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.refresh),
                    label: Text('Analisis Lagi'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    icon: Icon(Icons.home),
                    label: Text('Beranda'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getRecommendation() {
    switch (result.riskLevel) {
      case 'TINGGI':
        return 'Segera konsultasikan dengan dokter spesialis kulit (dermatolog). Hasil menunjukkan kemungkinan lesi berbahaya yang memerlukan pemeriksaan medis lebih lanjut.';
      case 'SEDANG':
        return 'Disarankan untuk berkonsultasi dengan dokter. Lakukan pemantauan rutin dan perhatikan perubahan pada lesi kulit.';
      default:
        return 'Kemungkinan lesi jinak, namun tetap lakukan pemeriksaan rutin dan konsultasi dengan dokter jika ada perubahan.';
    }
  }
}