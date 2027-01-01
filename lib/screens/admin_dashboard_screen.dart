import 'package:flutter/material.dart';

import '../services/issue_report_service.dart';
import 'admin_reports_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  final IssueReportService _reportService = IssueReportService();

  late Future<List<IssueReport>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    _reportsFuture = _reportService.getReports();
  }

  Widget _statCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Card(
      color: Colors.white,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(height: 12),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF287A3D);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),

      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: FutureBuilder<List<IssueReport>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load report statistics.'),
            );
          }

          final reports = snapshot.data ?? [];

          final total = reports.length;

          final pending = reports
              .where((r) => r.status == 'Pending')
              .length;

          final underReview = reports
              .where((r) => r.status == 'Under Review')
              .length;

          final reviewed = reports
              .where((r) => r.status == 'Reviewed')
              .length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome, Administrator!',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Here is an overview of crop issue reports.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Report Statistics',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: [
                    _statCard(
                      'Total Reports',
                      total,
                      Icons.assignment,
                      green,
                    ),
                    _statCard(
                      'Pending',
                      pending,
                      Icons.pending_actions,
                      Colors.orange,
                    ),
                    _statCard(
                      'Under Review',
                      underReview,
                      Icons.manage_search,
                      Colors.blue,
                    ),
                    _statCard(
                      'Reviewed',
                      reviewed,
                      Icons.check_circle_outline,
                      Colors.teal,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AdminReportsScreen(),
                        ),
                      );

                      if (mounted) {
                        setState(_loadReports);
                      }
                    },
                    icon: const Icon(Icons.assignment_outlined),
                    label: const Text(
                      'Manage Crop Reports',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}