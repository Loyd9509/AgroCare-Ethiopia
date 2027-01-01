import 'package:flutter/material.dart';
<<<<<<< HEAD

import 'crop_selection_screen.dart';
import 'history_screen.dart';
=======
import '../l10n/app_localizations.dart';
import 'crop_selection_screen.dart';
import 'report_issue_screen.dart';
import 'my_reports_screen.dart';
>>>>>>> origin/feature/simera-frontend

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),
      appBar: AppBar(
        title: const Text(
          'AgroCare',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF287A3D),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
<<<<<<< HEAD
            const Text(
              'Welcome, Farmer!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
=======
            Text(
              l10n.welcomeFarmer,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
>>>>>>> origin/feature/simera-frontend
            ),
            const SizedBox(height: 8),
<<<<<<< HEAD
            const Text(
              'Your smart farming companion.',
              style: TextStyle(fontSize: 16, color: Colors.black54),
=======

            Text(
              l10n.smartFarmingCompanion,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
>>>>>>> origin/feature/simera-frontend
            ),
            const SizedBox(height: 25),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF287A3D),
                borderRadius: BorderRadius.circular(18),
              ),
<<<<<<< HEAD
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.eco, color: Colors.white, size: 42),
                  SizedBox(height: 15),
=======
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.eco,
                    color: Colors.white,
                    size: 42,
                  ),

                  const SizedBox(height: 15),

>>>>>>> origin/feature/simera-frontend
                  Text(
                    l10n.keepCropsHealthy,
                    style: const TextStyle(
                      fontSize: 21,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
<<<<<<< HEAD
                  SizedBox(height: 8),
                  Text(
                    'Identify crop diseases and get helpful farming advice.',
                    style: TextStyle(fontSize: 15, color: Colors.white),
=======

                  const SizedBox(height: 8),

                  Text(
                    l10n.identifyCropDiseases,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                    ),
>>>>>>> origin/feature/simera-frontend
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
<<<<<<< HEAD
            const Text(
              'Explore AgroCare',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
=======

            Text(
              l10n.exploreAgroCare,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
>>>>>>> origin/feature/simera-frontend
            ),
            const SizedBox(height: 15),
            _featureCard(
<<<<<<< HEAD
              Icons.history,
              'Diagnosis History',
              'See your previous diagnoses.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryScreen(),
                  ),
                );
              },
            ),
            _featureCard(
              Icons.grass,
              'Select Your Crop',
              'Choose the crop you want to examine.',
=======
              Icons.grass,
              l10n.selectYourCrop,
              l10n.chooseCropToExamine,
>>>>>>> origin/feature/simera-frontend
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CropSelectionScreen(),
                  ),
                );
              },
            ),
<<<<<<< HEAD
=======

>>>>>>> origin/feature/simera-frontend
            _featureCard(
              Icons.camera_alt,
              l10n.detectCropDisease,
              l10n.takeUploadCropImage,
            ),
            _featureCard(
              Icons.health_and_safety,
              l10n.cropHealth,
              l10n.maintainHealthyCrops,
            ),

            _featureCard(
              Icons.report_problem,
              l10n.reportNewIssue,
              l10n.reportUnfamiliarCropProblem,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReportIssueScreen(),
                  ),
                );
              },
            ),

            _featureCard(
              Icons.assignment_outlined,
              l10n.myReports,
              l10n.viewSubmittedReports,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyReportsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureCard(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xFF287A3D), size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
      ),
    );
  }
}
