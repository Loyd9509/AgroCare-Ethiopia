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
};
