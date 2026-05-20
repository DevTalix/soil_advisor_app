class AIEngine {
  static Map<String, dynamic> analyzeSoil({
    required double moisture,
    required double ph,
    required String soilType,
    required double farmSize,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    required String language,
  }) {
    String status = '';
    String statusEmoji = '';
    String crop = '';
    String fertilizer = '';
    double yieldMultiplier = 1.0;
    String riskWarning = '';

    // Moisture-based primary analysis
    if (moisture < 20) {
      status = language == 'lg' ? 'ENNYOGOGA EY\'AMAANYI' : 'CRITICALLY DRY';
      statusEmoji = '🏜️';
      crop = language == 'lg' ? 'MUWOGO' : 'CASSAVA';
      yieldMultiplier = 0.6;
      riskWarning = language == 'lg' 
          ? 'Ettaka lyo linnyogoga nnyo. Fuka amazzi mangu oba ebirime bijja kufa.'
          : 'Soil critically dry. Irrigate immediately or crops will fail.';
    } else if (moisture < 40) {
      status = language == 'lg' ? 'ENNYOGOGA' : 'DRY';
      statusEmoji = '☀️';
      crop = language == 'lg' ? 'BIJANJAALO' : 'BEANS';
      yieldMultiplier = 0.75;
      riskWarning = language == 'lg'
          ? 'Ettaka lyo linnyogoga. Fuka amazzi mu saawa 24.'
          : 'Soil is dry. Water within 24 hours for optimal growth.';
    } else if (moisture < 60) {
      status = language == 'lg' ? 'ENNUNGI' : 'OPTIMAL';
      statusEmoji = '🌟';
      crop = language == 'lg' ? 'KASOOLI' : 'MAIZE';
      yieldMultiplier = 1.0;
    } else if (moisture < 80) {
      status = language == 'lg' ? 'ENNYIKUVU' : 'WET';
      statusEmoji = '💧';
      crop = language == 'lg' ? 'OMUCEERE (Awanga)' : 'RICE (Upland)';
      yieldMultiplier = 0.85;
      riskWarning = language == 'lg'
          ? 'Ettaka lirimu amazzi maingi. Longosa emigga.'
          : 'Soil is wet. Improve drainage to prevent root rot.';
    } else {
      status = language == 'lg' ? 'AMAZZI MAINGI NYO' : 'WATERLOGGED';
      statusEmoji = '🌊';
      crop = language == 'lg' ? 'OMUCEERE (Mu mazzi)' : 'RICE (Paddy only)';
      yieldMultiplier = 0.7;
      riskWarning = language == 'lg'
          ? 'Ettaka lirimu amazzi maingi nnyo. Kola emigga mangu.'
          : 'Soil waterlogged. Create drainage channels immediately.';
    }

    // pH adjustment
    if (ph < 5.5) {
      riskWarning += language == 'lg'
          ? '\n\nEttaka lyo liri acidic nnyo. Yongera lime okutereeza pH.'
          : '\n\nSoil is too acidic. Add lime to raise pH level.';
      yieldMultiplier *= 0.8;
    } else if (ph > 8.0) {
      riskWarning += language == 'lg'
          ? '\n\nEttaka lyo liri alkaline nnyo. Yongera sulphur oba compost.'
          : '\n\nSoil is too alkaline. Add sulphur or organic compost.';
      yieldMultiplier *= 0.85;
    }

    // Soil type adjustment
    if (soilType == 'Sandy' && moisture < 50) {
      riskWarning += language == 'lg'
          ? '\n\nEttaka ly\'omusenyu lifiirwa amazzi mangu. Fuka buli kiseera.'
          : '\n\nSandy soil drains quickly. Water more frequently.';
      yieldMultiplier *= 0.9;
    } else if (soilType == 'Clay' && moisture > 60) {
      riskWarning += language == 'lg'
          ? '\n\nEttaka ly\'ebbumba likwata amazzi maingi. Longosa emigga.'
          : '\n\nClay soil retains water. Ensure proper drainage.';
      yieldMultiplier *= 0.9;
    }

    // Fertilizer recommendation
    fertilizer = _getFertilizerRecommendation(
      crop: crop,
      soilType: soilType,
      ph: ph,
      nitrogen: nitrogen,
      phosphorus: phosphorus,
      potassium: potassium,
      language: language,
    );

    // Yield estimation
    String yieldEstimate = _calculateYield(
      crop: crop,
      farmSize: farmSize,
      multiplier: yieldMultiplier,
      language: language,
    );

    return {
      'status': status,
      'statusEmoji': statusEmoji,
      'crop': crop,
      'fertilizer': fertilizer,
      'yieldEstimate': yieldEstimate,
      'riskWarning': riskWarning.trim(),
      'yieldMultiplier': yieldMultiplier,
    };
  }

  static String _getFertilizerRecommendation({
    required String crop,
    required String soilType,
    required double ph,
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    required String language,
  }) {
    String recommendation = '';
    bool isLuganda = language == 'lg';

    // Base NPK recommendations per crop
    if (crop.contains('MAIZE') || crop.contains('KASOOLI')) {
      if (nitrogen != null && nitrogen < 20) {
        recommendation += isLuganda
            ? 'Urea: 60kg/eka (Nitrogen nnyingi)\n'
            : 'Urea: 60kg/acre (High Nitrogen)\n';
      } else {
        recommendation += isLuganda ? 'Urea: 50kg/eka\n' : 'Urea: 50kg/acre\n';
      }
      recommendation += isLuganda ? 'NPK (17:17:17): 50kg/eka\n' : 'NPK (17:17:17): 50kg/acre\n';
      recommendation += isLuganda
          ? 'Teeka: Wiiki 2 n\'6 oluvannyuma lw\'okusimba'
          : 'Apply: Week 2 and 6 after planting';
    } else if (crop.contains('BEANS') || crop.contains('BIJANJAALO')) {
      recommendation += isLuganda ? 'DAP: 40kg/eka\n' : 'DAP: 40kg/acre\n';
      recommendation += isLuganda
          ? 'Compost: 300kg/eka\nTeeka: Nga tonnasimba'
          : 'Compost: 300kg/acre\nApply: Before planting';
    } else if (crop.contains('CASSAVA') || crop.contains('MUWOGO')) {
      recommendation += isLuganda
          ? 'Compost: 500kg/eka\nNPK: 25kg/eka\nTeeka: Wiiki 4 oluvannyuma lw\'okusimba'
          : 'Compost: 500kg/acre\nNPK: 25kg/acre\nApply: Week 4 after planting';
    } else if (crop.contains('RICE') || crop.contains('OMUCEERE')) {
      recommendation += isLuganda
          ? 'Urea: 40kg/eka\nNPK: 30kg/eka\nTeeka: Wiiki 3 n\'7'
          : 'Urea: 40kg/acre\nNPK: 30kg/acre\nApply: Week 3 and 7';
    }

    // pH-based adjustments
    if (ph < 5.5) {
      recommendation += isLuganda
          ? '\n\n+ Lime: 200kg/eka (okutereeza pH)'
          : '\n\n+ Lime: 200kg/acre (to raise pH)';
    } else if (ph > 8.0) {
      recommendation += isLuganda
          ? '\n\n+ Sulphur: 50kg/eka (okukkakkanya pH)'
          : '\n\n+ Sulphur: 50kg/acre (to lower pH)';
    }

    // Soil type adjustments
    if (soilType == 'Sandy') {
      recommendation += isLuganda
          ? '\n\n+ Yongera compost okukuuma amazzi'
          : '\n\n+ Add compost to improve water retention';
    } else if (soilType == 'Clay') {
      recommendation += isLuganda
          ? '\n\n+ Yongera omusenyu okutereeza emigga'
          : '\n\n+ Add sand to improve drainage';
    }

    return recommendation;
  }

  static String _calculateYield({
    required String crop,
    required double farmSize,
    required double multiplier,
    required String language,
  }) {
    double baseYield = 0;
    String unit = language == 'lg' ? 'sawa' : 'bags';

    if (crop.contains('MAIZE') || crop.contains('KASOOLI')) {
      baseYield = 35 * farmSize * multiplier;
      unit = language == 'lg' ? 'sawa' : 'bags';
    } else if (crop.contains('BEANS') || crop.contains('BIJANJAALO')) {
      baseYield = 12 * farmSize * multiplier;
      unit = language == 'lg' ? 'sawa' : 'bags';
    } else if (crop.contains('CASSAVA') || crop.contains('MUWOGO')) {
      baseYield = 15 * farmSize * multiplier;
      unit = language == 'lg' ? 'tooni' : 'tons';
    } else if (crop.contains('RICE') || crop.contains('OMUCEERE')) {
      baseYield = 25 * farmSize * multiplier;
      unit = language == 'lg' ? 'sawa' : 'bags';
    }

    return '${baseYield.toStringAsFixed(1)} $unit';
  }

  static List<String> getAlternativeCrops({
    required double moisture,
    required double ph,
    required String soilType,
    required String language,
  }) {
    List<String> alternatives = [];
    bool isLuganda = language == 'lg';

    if (moisture >= 40 && moisture <= 70 && ph >= 5.5 && ph <= 7.5) {
      alternatives.addAll(isLuganda
          ? ['KASOOLI', 'BIJANJAALO', 'ENNYANYA', 'NAKATI']
          : ['MAIZE', 'BEANS', 'TOMATOES', 'VEGETABLES']);
    } else if (moisture < 40) {
      alternatives.addAll(isLuganda
          ? ['MUWOGO', 'OBULO', 'BIJANJAALO']
          : ['CASSAVA', 'MILLET', 'BEANS']);
    } else if (moisture > 70) {
      alternatives.addAll(isLuganda
          ? ['OMUCEERE', 'SUKUMAWIKI', 'NAKATI']
          : ['RICE', 'KALE', 'VEGETABLES']);
    }

    return alternatives;
  }
}
