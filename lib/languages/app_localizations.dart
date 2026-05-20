import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
  _AppLocalizationsDelegate();

  // All app text
  static Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Soil Fertility Advisor',
      'test_soil': 'Test Soil',
      'dashboard': 'Dashboard',
      'history': 'History',
      'settings': 'Settings',
      'moisture': 'Moisture',
      'ph_level': 'pH Level',
      'soil_type': 'Soil Type',
      'farm_size': 'Farm Size',
      'analyze': 'ANALYZE SOIL',
      'soil_test_result': 'SOIL TEST RESULT',
      'status': 'Status',
      'crop': 'Crop',
      'fertilizer': 'Fertilizer',
      'expected_yield': 'Expected Yield',
      'save': 'Save Result',
      'delete': 'Delete',
      'soil_passport': 'Soil Passport',
      'input_mode': 'Input Mode',
      'manual': 'Manual',
      'sensor': 'Sensor',
      'acres': 'acres',
      'bags': 'bags',
      'tons': 'tons',
      'critically_dry': 'CRITICALLY DRY',
      'dry': 'DRY',
      'optimal': 'OPTIMAL',
      'wet': 'WET',
      'waterlogged': 'WATERLOGGED',
      'cassava': 'CASSAVA',
      'beans': 'BEANS',
      'maize': 'MAIZE',
      'rice_upland': 'RICE (Upland)',
      'rice_paddy': 'RICE (Paddy only)',
      'farm_summary': 'Farm Summary',
      'soil_health': 'Soil Health',
      'nutrients': 'Nutrients',
      'organic_matter': 'Organic Matter',
      'no_tests': 'No tests saved yet',
      'language': 'Language',
      'english': 'English',
      'luganda': 'Luganda',
      'soil_passport_card': 'SOIL PASSPORT CARD',
      'farm_location': 'Bamunanika Sub-County, Luwero District',
      'recommended_crop': 'Recommended Crop',
      'fertilizer_plan': 'Fertilizer Plan',
      'save_success': 'Result saved successfully!',
    },
    'lg': {
      'app_title': 'Omuyambi w\'Obulimi',
      'test_soil': 'Gezesa Ettaka',
      'dashboard': 'Akawunta',
      'history': 'Ebyafaayo',
      'settings': 'Ensengeka',
      'moisture': 'Amazzi mu Ttaka',
      'ph_level': 'Omuwendo gwa pH',
      'soil_type': 'Ekika ky\'Ettaka',
      'farm_size': 'Obunene bw\'Ennimiro',
      'analyze': 'KEBERA ETTAKA',
      'soil_test_result': 'EBYAFUNZE MU KUKEBERA',
      'status': 'Embeera',
      'crop': 'Ekirime',
      'fertilizer': 'Ebigimusa',
      'expected_yield': 'Ebirime by\'Osuubira',
      'save': 'Tereka Ebyafunze',
      'delete': 'Sazaawo',
      'soil_passport': 'Pasi Poota y\'Ettaka',
      'input_mode': 'Engeri y\'Okuyingiza',
      'manual': 'N\'emikono',
      'sensor': 'Sensor',
      'acres': 'eka',
      'bags': 'sawa',
      'tons': 'tooni',
      'critically_dry': 'ENNYOGOGA EY\'AMAANYI',
      'dry': 'ENNYOGOGA',
      'optimal': 'ENNUNGI',
      'wet': 'ENNYIKUVU',
      'waterlogged': 'AMAZZI MAINGI NYO',
      'cassava': 'MUWOGO',
      'beans': 'BIJANJAALO',
      'maize': 'KASOOLI',
      'rice_upland': 'OMUCEERE (Awanga)',
      'rice_paddy': 'OMUCEERE (Mu mazzi)',
      'farm_summary': 'Okutwalira Awamu',
      'soil_health': 'Obulamu bw\'Ettaka',
      'nutrients': 'Ebiriisa',
      'organic_matter': 'Ebigimusa eby\'Obulonde',
      'no_tests': 'Tewali byafunze',
      'language': 'Olulimi',
      'english': 'Olungereza',
      'luganda': 'Oluganda',
      'soil_passport_card': 'PASI POOTA Y\'ETTAKA',
      'farm_location': 'Bamunanika, Luwero',
      'recommended_crop': 'Ekirime eky\'Okulima',
      'fertilizer_plan': 'Entegeka y\'Ebigimusa',
      'save_success': 'Ebyafunze bitekeddwa!',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key]!;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'lg'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}