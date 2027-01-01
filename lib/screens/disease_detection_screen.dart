import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/diagnosis_service.dart';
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
  final DiseaseClassifier _classifier = DiseaseClassifier();
  final DiagnosisService _diagnosisService = DiagnosisService();

  File? selectedImage;
  String? _diagnosisId;

  bool _isLoading = false;
  bool _modelLoaded = false;

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = File(image.path);
          _diagnosisId = null; // New photo, new ID.
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not select image: $e')));
    }
  }

  Crop _getSelectedCrop() {
    switch (widget.cropName.toLowerCase().trim()) {
      case 'tomato':
        return Crop.tomato;

      case 'maize':
        return Crop.maize;

      case 'potato':
        return Crop.potato;

      default:
        throw StateError('Unsupported crop: ${widget.cropName}');
    }
  }

  Future<void> _saveDiagnosis(
    String id,
    Diagnosis diagnosis,
    ScaffoldMessengerState messenger,
  ) async {
    debugPrint('SAVE CHECK: label=${diagnosis.label}, '
        'confidence=${diagnosis.confidence}, '
        'mismatch=${diagnosis.isCropMismatch}, '
        'loggedIn=${await _diagnosisService.isLoggedIn}');

    // Do not save uncertain results.
    if (!_diagnosisService.canSave(diagnosis)) return;

    if (!await _diagnosisService.isLoggedIn) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Log in to save your results.')),
      );
      return;
    }

    try {
      await _diagnosisService.save(id: id, diagnosis: diagnosis);
      messenger.showSnackBar(
        const SnackBar(content: Text('Saved to your history.')),
      );
    } catch (error) {
      debugPrint('Save failed: $error');
      messenger.showSnackBar(
        SnackBar(
          content: const Text(
            'Could not save. Check your internet and try again.',
          ),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () => _saveDiagnosis(id, diagnosis, messenger),
          ),
        ),
      );
    }
  }

  Future<void> analyseImage() async {
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or take a photo first.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Load the AI model once.
      if (!_modelLoaded) {
        await _classifier.load();
        _modelLoaded = true;
      }

      // Read the selected photo.
      final imageBytes = await selectedImage!.readAsBytes();

      // Identify the selected crop.
      final crop = _getSelectedCrop();

      // Run the AI model.
      final diagnosis = _classifier.classify(imageBytes, crop);

      if (diagnosis.isCropMismatch) {
        if (!mounted) return;

        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Crop Mismatch'),
            content: Text(
              'You selected ${widget.cropName}, but the AI predicts '
              'that this photo may be ${diagnosis.predictedCrop}.\n\n'
              'Please check the photo and select the correct crop.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );

        return;
      }

      // Get disease information and recommendations.
      final advice = RecommendationService().advise(diagnosis);

      if (!mounted) return;

      // Save the result before showing it.
      _diagnosisId ??= DiagnosisService.newId();
      await _saveDiagnosis(
        _diagnosisId!,
        diagnosis,
        ScaffoldMessenger.of(context),
      );

      if (!mounted) return;

      // Open the result screen.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            cropName: widget.cropName,
            diseaseName: advice.info?.name ?? 'Unable to identify disease',
            confidence: '${(diagnosis.confidence * 100).toStringAsFixed(1)}%',
            description:
                advice.info?.description ?? advice.messages.join('\n\n'),
            recommendation: [
              if (advice.info != null) ...advice.info!.management,
              ...advice.messages,
            ].join('\n\n'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Analysis failed: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _classifier.close();
    super.dispose();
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Selected Crop: ${widget.cropName}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF287A3D),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF287A3D)),
              ),
              child: selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(selectedImage!, fit: BoxFit.cover),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 65,
                          color: Color(0xFF287A3D),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Your crop photo will appear here',
                          style: TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: _isLoading
                  ? null
                  : () => pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take a Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF287A3D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isLoading
                  ? null
                  : () => pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF287A3D),
                padding: const EdgeInsets.all(15),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _isLoading ? null : analyseImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF174D29),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              child: _isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Analyzing Image...'),
                      ],
                    )
                  : const Text('Analyse Image', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 15),
            const Text(
              'For better results, take a clear photo of the crop leaf in good lighting.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

