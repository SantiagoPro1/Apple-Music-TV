import 'package:just_audio/just_audio.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  final AudioPlayer _player = AudioPlayer();

  factory AudioService() {
    return _instance;
  }

  AudioService._internal();

  AudioPlayer get player => _player;

  Future<void> playMockStream({required String title, required String artist, String? url}) async {
    if (url == null || url.isEmpty) {
      print("URL de audio no válida para: $title");
      return;
    }

    try {
      print("--- Nueva petición de audio ---");
      print("URL: $url");
      
      // 1. Detenemos cualquier reproducción actual de forma agresiva
      await _player.stop();
      
      // 2. Cargamos la nueva fuente de audio
      await _player.setUrl(url);
      
      // 3. ¡A sonar!
      _player.play();
      print("Reproducción iniciada con éxito.");
    } catch (e) {
      print("Error crítico en AudioService: $e");
    }
  }
}
