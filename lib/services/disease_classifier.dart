import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

/// The three crops. The values match the start of the names in labels.txt.
enum Crop {
  tomato('Tomato___'),
  maize('Corn_(maize)___'),
  potato('Potato___');

  const Crop(this.labelPrefix);
  final String labelPrefix;
}

/// The answer that goes back to the diagnosis screen.
class Diagnosis {
  const Diagnosis(this.label, this.confidence);

  final String label;
  final double confidence; // from 0.0 to 1.0

  /// Below this, the app should ask for a new photo.
  bool get isConfident => confidence >= 0.7;
}

class DiseaseClassifier {
  static const String _modelPath =
      'assets/models/mobilenet_frozen_float16.tflite';
  static const String _labelsPath = 'assets/models/labels.txt';
  static const int _size = 224;

  Interpreter? _interpreter;
  List<String> _labels = [];

  /// Call this once before classify().
  Future<void> load() async {
    final text = await rootBundle.loadString(_labelsPath);
    _labels = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    _interpreter = await Interpreter.fromAsset(_modelPath);
  }

  /// Takes the bytes of a photo and the crop that the farmer selected.
  Diagnosis classify(Uint8List photoBytes, Crop crop) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('Call load() before classify().');
    }

    // 1. Read the photo
    final decoded = img.decodeImage(photoBytes);
    if (decoded == null) {
      throw const FormatException('This file is not a readable image.');
    }

    // 2. Turn it the right way up, then resize to 224 x 224
    final resized = img.copyResize(
      img
          .bakeOrientation(decoded)
          .convert(format: img.Format.uint8, numChannels: 3),
      width: _size,
      height: _size,
      interpolation: img.Interpolation.linear,
    );

    // 3. Make the input: 1 image, 224 rows, 224 columns, 3 colours.
    // Values stay from 0 to 255 because the model rescales them itself.
    final input = [
      List.generate(
        _size,
        (y) => List.generate(_size, (x) {
          final pixel = resized.getPixel(x, y);
          return [pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
        }),
      ),
    ];

    // 4. Run the model. It fills in one score for each class.
    final output = [List<double>.filled(_labels.length, 0)];
    interpreter.run(input, output);
    final scores = output.first;

    // 5. Keep the highest score among the selected crop's classes
    var best = -1;
    for (var i = 0; i < _labels.length; i++) {
      if (!_labels[i].startsWith(crop.labelPrefix)) continue;
      if (best == -1 || scores[i] > scores[best]) best = i;
    }

    return Diagnosis(_labels[best], scores[best]);
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
