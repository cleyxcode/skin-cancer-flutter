class PredictionResult {
  final String className;
  final double confidence;
  final Map<String, double> allPredictions;

  PredictionResult({
    required this.className,
    required this.confidence,
    required this.allPredictions,
  });

  // Deskripsi lengkap kelas
  String get classDescription {
    switch (className) {
      case 'akiec':
        return 'Actinic Keratoses - Lesi prakanker yang disebabkan paparan sinar UV';
      case 'bcc':
        return 'Basal Cell Carcinoma - Jenis kanker kulit yang paling umum';
      case 'bkl':
        return 'Benign Keratosis-like Lesions - Lesi jinak mirip keratosis';
      case 'df':
        return 'Dermatofibroma - Tumor jinak pada kulit';
      case 'mel':
        return 'Melanoma - Jenis kanker kulit yang paling berbahaya';
      case 'nv':
        return 'Melanocytic Nevi - Tahi lalat normal (jinak)';
      case 'vasc':
        return 'Vascular Lesions - Lesi pembuluh darah (jinak)';
      default:
        return className;
    }
  }

  // Status risiko
  String get riskLevel {
    switch (className) {
      case 'mel':
        return 'TINGGI';
      case 'bcc':
      case 'akiec':
        return 'SEDANG';
      default:
        return 'RENDAH';
    }
  }

  // Warna untuk UI berdasarkan risiko
  String get riskColor {
    switch (riskLevel) {
      case 'TINGGI':
        return 'red';
      case 'SEDANG':
        return 'orange';
      default:
        return 'green';
    }
  }
}