import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'disease_classifier.dart';

class DiagnosisService {
  final SupabaseClient _client = Supabase.instance.client;

  // Model label -> slug in the diseases table.
  static const Map<String, String> _slugs = {
    'Tomato___Early_blight': 'tomato-early-blight',
    'Tomato___Late_blight': 'tomato-late-blight',
    'Tomato___healthy': 'tomato-healthy',
    'Corn_(maize)___Common_rust_': 'maize-common-rust',
    'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot':
        'maize-gray-leaf-spot',
    'Corn_(maize)___healthy': 'maize-healthy',
    'Potato___Early_blight': 'potato-early-blight',
    'Potato___Late_blight': 'potato-late-blight',
    'Potato___healthy': 'potato-healthy',
  };

  bool get isLoggedIn => _client.auth.currentUser != null;

  bool canSave(Diagnosis diagnosis) =>
      !diagnosis.isCropMismatch &&
      diagnosis.isConfident &&
      _slugs.containsKey(diagnosis.label);

  // Create one ID per analysis, and reuse it when retrying.
  static String newId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  Future<void> save({required String id, required Diagnosis diagnosis}) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Please log in to save your diagnosis.');
    }
    if (!canSave(diagnosis)) {
      throw StateError('This result cannot be saved.');
    }

    final disease = await _client
        .from('diseases')
        .select('id, crop_id')
        .eq('slug', _slugs[diagnosis.label]!)
        .single()
        .timeout(const Duration(seconds: 15));

    try {
      await _client
          .from('diagnoses')
          .insert({
            'id': id,
            'user_id': user.id,
            'crop_id': disease['crop_id'],
            'disease_id': disease['id'],
            'predicted_label': diagnosis.label,
            'confidence': diagnosis.confidence.clamp(0.0, 1.0),
          })
          .timeout(const Duration(seconds: 15));
    } on PostgrestException catch (error) {
      // 23505 means this ID was already saved.
      if (error.code != '23505') rethrow;
    }
  }
}
