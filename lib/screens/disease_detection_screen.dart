import '../services/leaf_gate.dart';
import 'package:flutter/foundation.dart';
import '../services/photo_quality.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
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

  File? selectedImage;
  String? _diagnosisId;
  final DiagnosisService _diagnosisService = DiagnosisService();

  bool _isLoading = false;
  bool _modelLoaded = false;

  Future<void> pickImage(ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = File(image.path);
          _diagnosisId = null;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${l10n.couldNotSelectImage} $e')));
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

  String _localizedCropName(AppLocalizations l10n) {
    switch (widget.cropName.toLowerCase().trim()) {
      case 'tomato':
        return l10n.tomato;
      case 'potato':
        return l10n.potato;
      case 'maize':
        return l10n.maize;
      default:
        return widget.cropName;
    }
  }

  Future<void> _saveDiagnosis(
    String id,
    Diagnosis diagnosis,
    ScaffoldMessengerState messenger,
  ) async {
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
        const SnackBar(content: Text('Could not save the result.')),
      );
    }
  }

  Future<void> analyseImage() async {
    final l10n = AppLocalizations.of(context)!;

    if (selectedImage == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.selectImageFirst)));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (!_modelLoaded) {
        await _classifier.load();
        _modelLoaded = true;
      }

      final imageBytes = await selectedImage!.readAsBytes();

      final problem = await compute(checkPhotoQuality, imageBytes);
      if (!mounted) return;
      if (problem != null) {
        final am = Localizations.localeOf(context).languageCode == 'am';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(photoProblemMessage(problem, am))),
        );
        return;
      }
      final isLeaf = await isSupportedLeaf(imageBytes);
      if (!mounted) return;
      if (!isLeaf) {
        final am = Localizations.localeOf(context).languageCode == 'am';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(notLeafMessage(am))));
        return;
      }

      final crop = _getSelectedCrop();

      final diagnosis = _classifier.classify(imageBytes, crop);

      if (diagnosis.isCropMismatch) {
        if (!mounted) return;

        final selectedCrop = _localizedCropName(l10n);

        final predictedCrop = switch (diagnosis.predictedCrop
            .toLowerCase()
            .trim()) {
          'tomato' => l10n.tomato,
          'potato' => l10n.potato,
          'maize' => l10n.maize,
          _ => diagnosis.predictedCrop,
        };

        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.cropMismatch),
            content: Text(
              l10n.cropMismatchMessage(selectedCrop, predictedCrop),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.ok),
              ),
            ],
          ),
        );

        return;
      }

      final advice = RecommendationService().advise(diagnosis);

      if (!mounted) return;

      _diagnosisId ??= DiagnosisService.newId();
      await _saveDiagnosis(
        _diagnosisId!,
        diagnosis,
        ScaffoldMessenger.of(context),
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            cropName: widget.cropName,
            diseaseName: advice.info?.name ?? l10n.unableIdentifyDisease,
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
          content: Text(l10n.analysisFailed(e.toString())),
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
    final l10n = AppLocalizations.of(context)!;
    final localizedCrop = _localizedCropName(l10n);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        title: Text(
          l10n.diseaseDetection,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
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
              l10n.selectedCrop(localizedCrop),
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
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_a_photo_outlined,
                          size: 65,
                          color: Color(0xFF287A3D),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.cropPhotoPlaceholder,
                          style: const TextStyle(fontSize: 15),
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
              label: Text(l10n.takePhoto),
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
              label: Text(l10n.chooseGallery),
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
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(l10n.analyzingImage),
                      ],
                    )
                  : Text(
                      l10n.analyzeImage,
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
            const SizedBox(height: 15),
            Text(
              l10n.imageGuidance,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
