import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class ResultScreen extends StatelessWidget {
  final String cropName;
  final String diseaseName;
  final String confidence;
  final String description;
  final String recommendation;

  const ResultScreen({
    super.key,
    required this.cropName,
    required this.diseaseName,
    required this.confidence,
    required this.description,
    required this.recommendation,
  });

  String localizedCropName(AppLocalizations l10n) {
    switch (cropName.toLowerCase()) {
      case 'potato':
        return l10n.potato;
      case 'tomato':
        return l10n.tomato;
      case 'maize':
        return l10n.maize;
      default:
        return cropName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        title: Text(
          l10n.diagnosisResult,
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(
                Icons.verified_outlined,
                size: 75,
                color: Color(0xFF287A3D),
              ),
            ),
            const SizedBox(height: 15),

            Center(
              child: Text(
                l10n.analysisComplete,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            _resultCard(
              title: l10n.selectedCropLabel,
              content: localizedCropName(l10n),
              icon: Icons.grass,
            ),

            _resultCard(
              title: l10n.detectedCondition,
              content: diseaseName,
              icon: Icons.health_and_safety_outlined,
            ),

            _resultCard(
              title: l10n.modelConfidence,
              content: confidence,
              icon: Icons.analytics_outlined,
            ),

            const SizedBox(height: 20),

            Text(
              l10n.aboutCondition,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              description,
              style: const TextStyle(fontSize: 15),
            ),

            const SizedBox(height: 20),

            Text(
              l10n.recommendedAction,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFF287A3D),
                ),
              ),
              child: Text(
                recommendation,
                style: const TextStyle(fontSize: 15),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF287A3D),
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.backToHome),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultCard({
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF287A3D),
          size: 30,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(content),
      ),
    );
  }
}