
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

enum Crop {
  tomato('Tomato___'),
  maize('Corn_(maize)___'),
  potato('Potato___');

  const Crop(this.labelPrefix);

  final String labelPrefix;

  String get displayName {
    switch (this) {
      case Crop.tomato:
        return 'Tomato';
      case Crop.maize:
        return 'Maize';
      case Crop.potato:
        return 'Potato';
    }
  }
}

class Diagnosis {
  const Diagnosis({
    required this.label,
    required this.confidence,
    required this.predictedCrop,
    required this.isCropMismatch,
  });

  final String label;
  final double confidence;
  final String predictedCrop;
  final bool isCropMismatch;

  bool get isConfident => confidence >= 0.7;
}

class DiseaseClassifier {
  static const String _modelPath =
      'assets/models/mobilenet_frozen_float16.tflite';

  static const String _labelsPath = 'assets/models/labels.txt';

  static const int _size = 224;

  Interpreter? _interpreter;
  List<String> _labels = [];

  Future<void> load() async {
    final text = await rootBundle.loadString(_labelsPath);

    _labels = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    _interpreter = await Interpreter.fromAsset(_modelPath);
  }

  Diagnosis classify(
    Uint8List photoBytes,
    Crop selectedCrop,
  ) {
    final interpreter = _interpreter;

    if (interpreter == null) {
      throw StateError('Call load() before classify().');
    }

    final decoded = img.decodeImage(photoBytes);

    if (decoded == null) {
      throw const FormatException(
        'This file is not a readable image.',
      );
    }

    final resized = img.copyResize(
      img
          .bakeOrientation(decoded)
          .convert(format: img.Format.uint8, numChannels: 3),
      width: _size,
      height: _size,
      interpolation: img.Interpolation.linear,
    );

    final input = [
      List.generate(
        _size,
        (y) => List.generate(_size, (x) {
          final pixel = resized.getPixel(x, y);

          return [
            pixel.r.toDouble(),
            pixel.g.toDouble(),
            pixel.b.toDouble(),
          ];
        }),
      ),
    ];

    final output = [
      List<double>.filled(_labels.length, 0),
    ];

    interpreter.run(input, output);

    final scores = output.first;

    // Find the highest prediction across all crops.
    var best = -1;

    for (var i = 0; i < _labels.length; i++) {
      if (best == -1 || scores[i] > scores[best]) {
        best = i;
      }
    }

    if (best == -1) {
      throw StateError('No disease labels were found.');
    }

    final predictedLabel = _labels[best];

    String? predictedCrop;

    for (final crop in Crop.values) {
      if (predictedLabel.startsWith(crop.labelPrefix)) {
        predictedCrop = crop.displayName;
        break;
      }
    }

    if (predictedCrop == null) {
      throw StateError('Could not identify the predicted crop.');
    }

    return Diagnosis(
      label: predictedLabel,
      confidence: scores[best],
      predictedCrop: predictedCrop,
      isCropMismatch:
          predictedCrop != selectedCrop.displayName,
    );
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
