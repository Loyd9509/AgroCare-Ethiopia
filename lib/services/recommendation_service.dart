import '../data/disease_info.dart';
import 'disease_classifier.dart';

/// What the diagnosis screen should show.
class Advice {
  const Advice({required this.info, required this.messages});

  /// Null when the app is not sure enough to name a disease.
  final DiseaseInfo? info;

  /// Warnings and next steps, shown to the farmer.
  final List<String> messages;

  bool get needsNewPhoto => info == null;
}

class RecommendationService {
  Advice advise(Diagnosis diagnosis) {
    final info = diseaseInfoEnglish[diagnosis.label];
    final mayBeLateBlight = diagnosis.label.endsWith('Late_blight');

    if (info == null || !diagnosis.isConfident) {
      return Advice(
        info: null,
        messages: [
          'The app is not sure. Take a new photo of one leaf, close up, '
              'in good light.',
          if (mayBeLateBlight)
            'This could be late blight, which spreads very fast. Ask an '
                'agriculture extension worker today.'
          else
            'If the problem continues, ask an agriculture extension worker.',
        ],
      );
    }

    return Advice(
      info: info,
      messages: [
        if (mayBeLateBlight)
          'Urgent: this disease spreads very fast. Act today.',
        'This result comes from a computer model and can be wrong. Confirm '
            'it with an agriculture extension worker.',
      ],
    );
  }
}
