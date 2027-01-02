import 'package:flutter/foundation.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

Interpreter? _gate;

Future<bool> isSupportedLeaf(Uint8List bytes) async {
  _gate ??= await Interpreter.fromAsset(
    'assets/models/leaf_gate_float16.tflite',
  );

  final resized = img.copyResize(
    img
        .bakeOrientation(img.decodeImage(bytes)!)
        .convert(format: img.Format.uint8, numChannels: 3),
    width: 224,
    height: 224,
    interpolation: img.Interpolation.average,
  );

  final input = [
    List.generate(
      224,
      (y) => List.generate(224, (x) {
        final p = resized.getPixel(x, y);
        return [p.r.toDouble(), p.g.toDouble(), p.b.toDouble()];
      }),
    ),
  ];
  final output = [
    [0.0],
  ];

  _gate!.run(input, output);
  debugPrint('Leaf check score: ${output[0][0]}');
  return output[0][0] >= 0.5;
}

String notLeafMessage(bool am) => am
    ? '\u12ed\u1205 \u121d\u1235\u120d \u12e8\u121a\u12f0\u1308\u134d \u12e8\u1230\u1265\u120d \u1245\u1320\u120d \u12a0\u12ed\u1218\u1235\u120d\u121d\u1362 \u12a5\u1263\u12ad\u12ce \u12e8\u1272\u121b\u1272\u121d\u1363 \u12e8\u1260\u1246\u120e \u12c8\u12ed\u121d \u12e8\u12f5\u1295\u127d \u1245\u1320\u120d \u130d\u120d\u133d \u134e\u1276 \u12eb\u1295\u1231\u1362'
    : 'This image does not appear to be a supported crop leaf. Please take a clear picture of a Tomato, Maize, or Potato leaf.';