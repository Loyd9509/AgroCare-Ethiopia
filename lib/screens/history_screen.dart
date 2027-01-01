import 'package:flutter/material.dart';

import '../services/diagnosis_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DiagnosisService _service = DiagnosisService();

  late Future<List<Map<String, dynamic>>> _history;

  @override
  void initState() {
    super.initState();
    _history = _service.getHistory();
  }

  void _retry() {
    setState(() {
      _history = _service.getHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnosis History'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _history,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load diagnosis history.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final rows = snapshot.data ?? [];

          if (rows.isEmpty) {
            return const Center(
              child: Text('No diagnoses yet.'),
            );
          }

          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final crop = row['crop_name'] ?? 'Unknown crop';
              final disease = row['disease_name'] ?? 'Unknown disease';

              final confidence =
                  ((row['confidence'] as num) * 100)
                      .toStringAsFixed(1);

              final date = DateTime.parse(row['created_at'])
                  .toLocal()
                  .toString()
                  .substring(0, 16);

              return Card(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: ListTile(
                  leading: const Icon(Icons.eco),
                  title: Text('$crop: $disease'),
                  subtitle: Text(
                    'Confidence: $confidence%\n$date',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
