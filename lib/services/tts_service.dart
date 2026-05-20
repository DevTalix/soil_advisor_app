import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _tts = FlutterTts();
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (!_isInitialized) {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      _isInitialized = true;
    }
  }

  static Future<void> speak(String text, {String language = 'en'}) async {
    await init();

    String langCode = language == 'lg' ? 'sw' : 'en-US';
    await _tts.setLanguage(langCode);
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }

  // Pre-defined agricultural advice
  static String getAdvice(String status, String language) {
    if (language == 'lg') {
      switch (status) {
        case 'ENNYOGOGA EY\'AMAANYI':
          return 'Ettaka lyo linnyogoga nyo. Lina okufukirira. Simba muwogo oba obulo.';
        case 'ENNYOGOGA':
          return 'Ettaka lyo linnyogoga. Simba bijanjaalo oba kasooli. Fumbira n\'ebigimusa.';
        case 'ENNUNGI':
          return 'Ettaka lyo liri bulungi nnyo. Osaba simba kasooli, bijanjaalo, oba ennyama.';
        case 'ENNYIKUVU':
          return 'Ettaka lyo linnyikuvu. Simba omuceere. Tokifumbira kafo.';
        case 'AMAZZI MAINGI NYO':
          return 'Ettaka lyo lirimu amazzi maingi. Simba omuceere gwokka. Longosa emigga.';
        default:
          return 'Kebera ettaka lyo buli kiseera okumanya embeera yalyo.';
      }
    } else {
      switch (status) {
        case 'CRITICALLY DRY':
          return 'Your soil is critically dry. Irrigate immediately. Plant cassava or millet for best results.';
        case 'DRY':
          return 'Your soil is dry. Water within 24 hours. Plant beans or maize with proper fertilization.';
        case 'OPTIMAL':
          return 'Your soil moisture is optimal. Plant maize, beans, or vegetables for high yields.';
        case 'WET':
          return 'Your soil is wet. Plant upland rice. Reduce watering and improve drainage.';
        case 'WATERLOGGED':
          return 'Your soil is waterlogged. Only paddy rice is suitable. Create drainage channels immediately.';
        default:
          return 'Test your soil regularly for best farming results.';
      }
    }
  }
}