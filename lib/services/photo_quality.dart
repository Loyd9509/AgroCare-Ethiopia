import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

enum PhotoProblem { unreadable, tooSmall, tooDark, tooBright, blurry }

PhotoProblem? checkPhotoQuality(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return PhotoProblem.unreadable;
  if (min(decoded.width, decoded.height) < 224) return PhotoProblem.tooSmall;

  final small = max(decoded.width, decoded.height) > 256
      ? img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? 256 : null,
          height: decoded.height > decoded.width ? 256 : null,
          interpolation: img.Interpolation.linear,
        )
      : decoded;

  final w = small.width;
  final h = small.height;
  final gray = List<double>.filled(w * h, 0);
  var total = 0.0;

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = small.getPixel(x, y);
      final value = (0.299 * p.rNormalized +
              0.587 * p.gNormalized +
              0.114 * p.bNormalized) *
          255;
      gray[y * w + x] = value;
      total += value;
    }
  }

  var sum = 0.0;
  var sumSquares = 0.0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final edge =
          gray[i - 1] + gray[i + 1] + gray[i - w] + gray[i + w] - 4 * gray[i];
      sum += edge;
      sumSquares += edge * edge;
    }
  }

  final count = (w - 2) * (h - 2);
  final brightness = total / (w * h);
  final sharpness = sumSquares / count - pow(sum / count, 2);

  debugPrint('Photo check: brightness=$brightness sharpness=$sharpness');

  if (brightness < 40) return PhotoProblem.tooDark;
  if (brightness > 220) return PhotoProblem.tooBright;
  if (sharpness < 30) return PhotoProblem.blurry;
  return null;
}

String photoProblemMessage(PhotoProblem problem, bool am) {
  return switch (problem) {
    PhotoProblem.unreadable => am
        ? '\u134e\u1276\u12cd\u1295 \u121b\u1295\u1260\u1265 \u12a0\u120d\u1270\u127b\u1208\u121d\u1362 \u120c\u120b \u134e\u1276 \u12ed\u121d\u1228\u1321\u1362'
        : 'This photo could not be read. Please choose another one.',
    PhotoProblem.tooSmall => am
        ? '\u134e\u1276\u12cd \u1260\u1323\u121d \u1275\u1295\u123d \u1290\u12cd\u1362 \u120c\u120b \u134e\u1276 \u12eb\u1295\u1231\u1362'
        : 'This photo is too small. Please take another picture.',
    PhotoProblem.tooDark => am
        ? '\u134e\u1276\u12cd \u1260\u1323\u121d \u1328\u1208\u121b \u1290\u12cd\u1362 \u1260\u1325\u1229 \u1265\u122d\u1203\u1295 \u12a5\u1295\u12f0\u1308\u1293 \u12eb\u1295\u1231\u1362'
        : 'This photo is too dark. Please take it again in good light.',
    PhotoProblem.tooBright => am
        ? '\u134e\u1276\u12cd \u1260\u1323\u121d \u12f0\u121b\u1245 \u1290\u12cd\u1362 \u1283\u12ed\u1208\u129b \u1265\u122d\u1203\u1295 \u1233\u12ed\u1296\u122d \u12a5\u1295\u12f0\u1308\u1293 \u12eb\u1295\u1231\u1362'
        : 'This photo is too bright. Please avoid strong light.',
    PhotoProblem.blurry => am
        ? '\u134e\u1276\u12cd \u12f0\u1265\u12dd\u12df\u120d\u1362 \u1235\u120d\u12a9\u1295 \u1233\u12eb\u1295\u1240\u1233\u1245\u1231 \u12a5\u1295\u12f0\u1308\u1293 \u12eb\u1295\u1231\u1362'
        : 'This photo is blurry. Hold the phone still and try again.',
  };
}