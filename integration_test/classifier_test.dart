import 'dart:convert';

import 'package:agrocare_ethiopia/services/disease_classifier.dart';
import 'package:agrocare_ethiopia/services/recommendation_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'sample_photos.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('classifies sample leaf photos on the device', (tester) async {
    final classifier = DiseaseClassifier();
    await classifier.load();

    final answers = <String, String>{};

    for (final entry in samplePhotos.entries) {
      final crop = Crop.values.firstWhere(
        (c) => entry.key.startsWith(c.labelPrefix),
      );

      final timer = Stopwatch()..start();
      final result = classifier.classify(base64Decode(entry.value), crop);
      timer.stop();

      final advice = RecommendationService().advise(result);
      answers[entry.key] = result.label;

      debugPrint(
        'RESULT expected=${entry.key} got=${result.label} '
        'confidence=${(result.confidence * 100).toStringAsFixed(1)}% '
        'time=${timer.elapsedMilliseconds}ms '
        'needsNewPhoto=${advice.needsNewPhoto}',
      );
    }

    classifier.close();

    for (final entry in answers.entries) {
      expect(entry.value, entry.key);
    }
  });
}
