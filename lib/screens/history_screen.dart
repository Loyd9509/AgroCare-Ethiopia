import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> _history = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return [];

    return await client
        .from('diagnoses')
        .select(
          'confidence, created_at, predicted_label, '
          'crops(name), diseases(name)',
        )
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .timeout(const Duration(seconds: 15));
  }

  void _retry() {
    setState(() {
      _history = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = Supabase.instance.client.auth.currentUser != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Diagnosis History')),
      body: !loggedIn
          ? const Center(child: Text('Please log in to see your history.'))
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _history,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  debugPrint('History failed: ${snapshot.error}');
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load your history.'),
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
                  return const Center(child: Text('No diagnoses yet.'));
                }

                return ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    final crop = row['crops']?['name'] ?? 'Unknown crop';
                    final disease =
                        row['diseases']?['name'] ?? row['predicted_label'];
                    final confidence = row['confidence'] == null
                        ? '-'
                        : '${((row['confidence'] as num) * 100).toStringAsFixed(1)}%';
                    final date = DateTime.parse(row['created_at'])
                        .toLocal()
                        .toString()
                        .substring(0, 16);

                    return Card(
                      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: ListTile(
                        title: Text('$crop: $disease'),
                        subtitle: Text('Confidence: $confidence\n$date'),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
