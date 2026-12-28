
import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        title: const Text(
          'Diagnosis Result',
          style: TextStyle(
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
            const Center(
              child: Text(
                'Analysis Complete',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),

            _resultCard(
              title: 'Selected Crop',
              content: cropName,
              icon: Icons.grass,
            ),
            _resultCard(
              title: 'Detected Condition',
              content: diseaseName,
              icon: Icons.health_and_safety_outlined,
            ),
            _resultCard(
              title: 'Model Confidence',
              content: confidence,
              icon: Icons.analytics_outlined,
            ),

            const SizedBox(height: 20),
            const Text(
              'About the Condition',
              style: TextStyle(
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
            const Text(
              'Recommended Action',
              style: TextStyle(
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
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF287A3D),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Back to Home'),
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
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(content),
      ),
    );
  }
}
