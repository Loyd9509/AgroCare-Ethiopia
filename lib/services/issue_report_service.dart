import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IssueReport {
  final String id;
  final String crop;
  final String description;
  final String imagePath;
  final String status;
  final String createdAt;

  const IssueReport({
    required this.id,
    required this.crop,
    required this.description,
    required this.imagePath,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'crop': crop,
      'description': description,
      'imagePath': imagePath,
      'status': status,
      'createdAt': createdAt,
    };
  }

  factory IssueReport.fromJson(Map<String, dynamic> json) {
    return IssueReport(
      id: json['id'],
      crop: json['crop'],
      description: json['description'],
      imagePath: json['imagePath'],
      status: json['status'],
      createdAt: json['createdAt'],
    );
  }
}

class IssueReportService {
  static const String _storageKey = 'agrocare_issue_reports';

  Future<void> saveReport({
    required String crop,
    required String description,
    required File image,
  }) async {
    final preferences = await SharedPreferences.getInstance();

    // Create a permanent local copy of the image.
    final directory = await getApplicationDocumentsDirectory();

    final reportDirectory = Directory(
      '${directory.path}/issue_reports',
    );

    if (!await reportDirectory.exists()) {
      await reportDirectory.create(recursive: true);
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    final imageName = image.path.split(Platform.pathSeparator).last;

    final savedImage = await image.copy(
      '${reportDirectory.path}/${id}_$imageName',
    );

    final report = IssueReport(
      id: id,
      crop: crop,
      description: description,
      imagePath: savedImage.path,
      status: 'Pending',
      createdAt: DateTime.now().toIso8601String(),
    );

    final reports = await getReports();

    reports.add(report);

    final encodedReports = jsonEncode(
      reports.map((report) => report.toJson()).toList(),
    );

    await preferences.setString(_storageKey, encodedReports);
  }

  Future<List<IssueReport>> getReports() async {
    final preferences = await SharedPreferences.getInstance();

    final storedData = preferences.getString(_storageKey);

    if (storedData == null) {
      return [];
    }

    final decodedData = jsonDecode(storedData) as List;

    return decodedData
        .map(
          (item) => IssueReport.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
  Future<void> updateReportStatus({
  required String reportId,
  required String newStatus,
}) async {
  final preferences = await SharedPreferences.getInstance();

  final reports = await getReports();

  final updatedReports = reports.map((report) {
    if (report.id == reportId) {
      return IssueReport(
        id: report.id,
        crop: report.crop,
        description: report.description,
        imagePath: report.imagePath,
        status: newStatus,
        createdAt: report.createdAt,
      );
    }

    return report;
  }).toList();

  await preferences.setString(
    _storageKey,
    jsonEncode(
      updatedReports.map((report) => report.toJson()).toList(),
    ),
  );
}
}