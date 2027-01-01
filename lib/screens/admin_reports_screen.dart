import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/issue_report_service.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final IssueReportService _reportService = IssueReportService();

  List<IssueReport> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final reports = await _reportService.getReports();

    if (!mounted) return;

    setState(() {
      _reports = reports.reversed.toList();
      _isLoading = false;
    });
  }

  String _localizedStatus(AppLocalizations l10n, String status) {
    switch (status) {
      case 'Pending':
        return l10n.pending;
      case 'Under Review':
        return l10n.underReview;
      case 'Reviewed':
        return l10n.reviewed;
      default:
        return status;
    }
  }

  String _localizedCrop(AppLocalizations l10n, String crop) {
    switch (crop.toLowerCase()) {
      case 'tomato':
        return l10n.tomato;
      case 'potato':
        return l10n.potato;
      case 'maize':
        return l10n.maize;
      default:
        return crop;
    }
  }

  Future<void> _updateStatus(
    String reportId,
    String status,
  ) async {
    await _reportService.updateReportStatus(
      reportId: reportId,
      newStatus: status,
    );

    await _loadReports();

    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.statusUpdatedTo(_localizedStatus(l10n, status)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF287A3D);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F2),

      appBar: AppBar(
        title: Text(
          l10n.adminManageReports,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty
              ? Center(
                  child: Text(
                    l10n.noReportsSubmitted,
                    style: const TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final report = _reports[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (File(report.imagePath).existsSync())
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  File(report.imagePath),
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),

                            const SizedBox(height: 12),

                            Text(
                              _localizedCrop(l10n, report.crop),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: green,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(report.description),

                            const SizedBox(height: 8),

                            Text(
                              '${l10n.dateLabel}: ${report.createdAt.substring(0, 10)}',
                              style: const TextStyle(
                                color: Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 12),

                            DropdownButtonFormField<String>(
                              initialValue: report.status,
                              decoration: InputDecoration(
                                labelText: l10n.reportStatus,
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                'Pending',
                                'Under Review',
                                'Reviewed',
                              ].map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(
                                    _localizedStatus(l10n, status),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  _updateStatus(report.id, value);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}