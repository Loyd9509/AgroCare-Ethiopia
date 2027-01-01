/// Disease information shown after a diagnosis.
/// The keys must be exactly the same as the names in labels.txt.
class DiseaseInfo {
  const DiseaseInfo({
    required this.name,
    required this.description,
    required this.symptoms,
    required this.management,
  });

  final String name;
  final String description;
  final List<String> symptoms;
  final List<String> management;
}

const Map<String, DiseaseInfo> diseaseInfoEnglish = {
  // ---------------- Maize ----------------
  'Corn_(maize)___Common_rust_': DiseaseInfo(
    name: 'Maize Common Rust',
    description:
        'A fungal leaf disease (Puccinia sorghi). It is favoured by cool, '
        'wet weather.',
    symptoms: [
      'Small, long, raised bumps that are rust-brown to dark brown',
      'Bumps appear on both the upper and lower sides of the leaf',
      'In severe cases, leaves turn yellow and die',
    ],
    management: [
      'Check your field often, especially in cool and wet weather',
      'Plant resistant maize varieties next season',
      'If the disease is spreading fast, ask an agriculture extension '
          'worker whether a fungicide is needed',
    ],
  ),
  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': DiseaseInfo(
    name: 'Maize Gray Leaf Spot',
    description:
        'A fungal leaf disease (Cercospora). It is favoured by warm, very '
        'humid weather and survives in old maize leaves and stalks.',
    symptoms: [
      'Long, narrow, rectangular spots that are gray to brown',
      'Spots run along the leaf, between the veins',
      'Usually starts on the lower leaves and moves upward',
    ],
    management: [
      'Plant resistant maize varieties next season',
      'Rotate crops: do not plant maize again in the same place next season',
      'Manage old maize leaves and stalks after harvest',
      'For severe infection, ask an agriculture extension worker about '
          'fungicides',
    ],
  ),
  'Corn_(maize)___healthy': DiseaseInfo(
    name: 'Healthy Maize',
    description: 'No sign of the diseases this app knows was found.',
    symptoms: [],
    management: [
      'Keep checking your field regularly',
      'If you see unusual signs, ask an agriculture extension worker',
    ],
  ),

  // ---------------- Potato ----------------
  'Potato___Early_blight': DiseaseInfo(
    name: 'Potato Early Blight',
    description:
        'A fungal disease (Alternaria solani) of leaves, stems and tubers. '
        'It often attacks older or stressed plants.',
    symptoms: [
      'Small dark brown to black spots, first on the older, lower leaves',
      'Rings inside the spots, like a target',
      'Badly infected leaves dry and die',
    ],
    management: [
      'Keep plants strong with proper fertilizer, water and pest control',
      'Remove old potato plant remains after harvest',
      'Do not plant potato or tomato in the same place next season',
      'If the disease is spreading, ask an agriculture extension worker '
          'about fungicides',
    ],
  ),
  'Potato___Late_blight': DiseaseInfo(
    name: 'Potato Late Blight',
    description:
        'A very fast and destructive disease (Phytophthora infestans). It '
        'spreads quickly in cool, wet weather. Act immediately.',
    symptoms: [
      'Wet-looking green spots, often at the leaf tips or edges',
      'Spots quickly become large and dark brown or black',
      'White growth under the leaf in humid weather',
    ],
    management: [
      'Contact an agriculture extension worker immediately about treatment',
      'Tell nearby farmers, because the disease spreads between fields',
      'Use healthy seed potatoes and resistant varieties',
      'Remove infected tubers and leftover plants; do not leave them in '
          'piles',
    ],
  ),
  'Potato___healthy': DiseaseInfo(
    name: 'Healthy Potato',
    description: 'No sign of the diseases this app knows was found.',
    symptoms: [],
    management: [
      'Keep checking your field, especially in cool and wet weather',
      'If you see unusual signs, ask an agriculture extension worker',
    ],
  ),

  // ---------------- Tomato ----------------
  'Tomato___Early_blight': DiseaseInfo(
    name: 'Tomato Early Blight',
    description:
        'A fungal disease (Alternaria) of leaves, stems and fruit. It is '
        'favoured by warm, humid weather and wet leaves.',
    symptoms: [
      'Brown spots with rings inside, like a target',
      'Usually starts on the older, lower leaves and moves upward',
      'Badly infected leaves turn dry and die',
    ],
    management: [
      'Remove badly infected lower leaves and destroy them',
      'Water at the base of the plant and keep the leaves dry',
      'Remove old plant remains after harvest and rotate crops',
      'If the disease is spreading, ask an agriculture extension worker '
          'about fungicides',
    ],
  ),
  'Tomato___Late_blight': DiseaseInfo(
    name: 'Tomato Late Blight',
    description:
        'A very fast and destructive disease (Phytophthora infestans). It '
        'also attacks potato. Act immediately.',
    symptoms: [
      'Large olive-green to brown spots on the leaves',
      'White growth under the leaf in humid weather',
      'Brown spots on stems and firm brown spots on fruit',
    ],
    management: [
      'Contact an agriculture extension worker immediately about treatment',
      'Remove and destroy badly infected plants',
      'Check nearby tomato and potato fields and tell your neighbours',
      'Use resistant varieties next season',
    ],
  ),
  'Tomato___healthy': DiseaseInfo(
    name: 'Healthy Tomato',
    description: 'No sign of the diseases this app knows was found.',
    symptoms: [],
    management: [
      'Keep checking your plants regularly',
      'If you see unusual signs, ask an agriculture extension worker',
    ],
  ),
};
