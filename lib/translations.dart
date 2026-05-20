class Translations {
  static Map<String, Map<String, String>> data = {
    'english': {
      'app_title': 'Soil Fertility Advisor',
      'test_soil': 'Test Soil',
      'dashboard': 'Dashboard',
      'history': 'History',
      'moisture': 'Moisture',
      'ph_level': 'pH Level',
      'soil_type': 'Soil Type',
      'farm_size': 'Farm Size',
      'analyze': 'ANALYZE SOIL',
      'result': 'SOIL TEST RESULT',
      'status': 'Status',
      'crop': 'Crop',
      'fertilizer': 'Fertilizer',
      'yield': 'Expected Yield',
      'save': 'Save Result',
      'delete': 'Delete',
      'acres': 'acres',
      'bags': 'bags',
      'tons': 'tons',
    },
    'luganda': {
      'app_title': 'Omuyambi w\'Obulimi',
      'test_soil': 'Testinga Ettaka',
      'dashboard': 'Akawunta',
      'history': 'Ebyafaayo',
      'moisture': 'Amazzi mu Ttaka',
      'ph_level': 'Omuwendo gwa pH',
      'soil_type': 'Ekika ky\'Ettaka',
      'farm_size': 'Obunene bw\'Ennimiro',
      'analyze': 'KEBERA ETTAKA',
      'result': 'EBIVUDE MU KUKEBERA',
      'status': 'Embeera',
      'crop': 'Ekirime',
      'fertilizer': 'Ebigimusa',
      'yield': 'Ebirime by\'Osuubira',
      'save': 'Tereka',
      'delete': 'Sazaawo',
      'acres': 'eka',
      'bags': 'Ensawo',
      'tons': 'tooni',
    },
  };

  static String get(String key, String language) {
    return data[language]?[key] ?? data['english']?[key] ?? key;
  }
}