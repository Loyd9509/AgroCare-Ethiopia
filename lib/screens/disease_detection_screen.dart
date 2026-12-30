import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/disease_classifier.dart';
import '../services/recommendation_service.dart';
import 'result_screen.dart';

class DiseaseDetectionScreen extends StatefulWidget {
  final String cropName;

  const DiseaseDetectionScreen({super.key, required this.cropName});

  @override
  State<DiseaseDetectionScreen> createState() => _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState extends State<DiseaseDetectionScreen> {
  final ImagePicker picker = ImagePicker();
  final DiseaseClassifier classifier = DiseaseClassifier();

  File? selectedImage;
  bool modelReady = false;
  bool analysing = false;

  @override
  void initState() {
    super.initState();
    loadModel();
  }

  @override
  void dispose() {
    classifier.close();
    super.dispose();
  }

  // Load the TFLite model once, when this screen opens
  Future<void> loadModel() async {
    try {
      await classifier.load();
      if (mounted) {
        setState(() {
          modelReady = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load the disease model: $e')),
      );
    }
  }

  // Turns the crop name from the crop screen into the model's crop
  Crop get selectedCrop {
    switch (widget.cropName) {
      case 'Potato':
        return Crop.potato;
      case 'Tomato':
        return Crop.tomato;
      case 'Maize':
        return Crop.maize;
      default:
        throw StateError('Unknown crop: ${widget.cropName}');
    }
  }

  // Select an image from camera or gallery
  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not select image: $e')));
    }
  }

  // Analyse button: run the model, then show the result
  Future<void> analyseImage() async {
    final image = selectedImage;

    if (image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a crop image first.')),
      );
      return;
    }

    if (!modelReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The disease model is still loading. Please wait.'),
        ),
      );
      return;
    }

    if (analysing) return;

    setState(() {
      analysing = true;
    });
    // Give the screen a moment to show "Analysing..." before the work starts
    await Future.delayed(const Duration(milliseconds: 50));

    try {
      final bytes = await image.readAsBytes();
      final diagnosis = classifier.classify(bytes, selectedCrop);
      final advice = RecommendationService().advise(diagnosis);

      if (!mounted) return;

      final info = advice.info;

      if (info == null) {
        // The model is not sure: do not name a disease
        await showNotSureDialog(advice.messages);
      } else {
        final description = StringBuffer(info.description);
        if (info.symptoms.isNotEmpty) {
          description.write('\n\nSigns to look for:');
          for (final sign in info.symptoms) {
            description.write('\n• $sign');
          }
        }

        final recommendation = StringBuffer(advice.messages.join('\n\n'));
        if (info.management.isNotEmpty) {
          recommendation.write('\n\nWhat you can do:');
          for (final step in info.management) {
            recommendation.write('\n• $step');
          }
        }

        final confidence =
            '${(diagnosis.confidence * 100).toStringAsFixed(0)}%';

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              cropName: widget.cropName,
              diseaseName: info.name,
              confidence: confidence,
              description: description.toString(),
              recommendation: recommendation.toString(),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not analyse the image: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          analysing = false;
        });
      }
    }
  }

  // Shown when the model is not confident enough
  Future<void> showNotSureDialog(List<String> messages) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('We are not sure'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final message in messages)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(message),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),

      appBar: AppBar(
        title: const Text(
          'Disease Detection',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF287A3D),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Check Your Crop Health',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text(
              'Selected crop: ${widget.cropName}',
              style: const TextStyle(
                fontSize: 17,
                color: Color(0xFF287A3D),
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Upload a crop image',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // Image preview
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF287A3D),
                    width: 1.5,
                  ),
                ),

                child: selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            size: 75,
                            color: Color(0xFF287A3D),
                          ),
                          SizedBox(height: 15),
                          Text(
                            'Add a photo of your crop',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Take a clear picture of one leaf, close up, '
                            'on a plain background in good light.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          selectedImage!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // Camera button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  pickImage(ImageSource.camera);
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take a Photo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF287A3D),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Gallery button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  pickImage(ImageSource.gallery);
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose from Gallery'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF287A3D),
                  side: const BorderSide(color: Color(0xFF287A3D)),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Analyse Image button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: analysing ? null : analyseImage,
                icon: analysing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.analytics),
                label: Text(analysing ? 'Analysing...' : 'Analyse Image'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF287A3D),
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 12),

            const Center(
              child: Text(
                'AgroCare supports offline disease diagnosis.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
