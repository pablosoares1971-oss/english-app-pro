import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioManager {
  // Dois players: um para música (loop) e um para efeitos (tiro curto)
  static final AudioPlayer _bgPlayer = AudioPlayer();
  static final AudioPlayer _sfxPlayer = AudioPlayer();
  
  // Estado interno
  static bool _isMusicOn = true;
  static bool _isSfxOn = true;
  static double _currentVolume = 0.5;

  // --- GETTERS (As "Maçanetas" para a UI) ---
  static bool get isMusicOn => _isMusicOn;
  static bool get isSfxOn => _isSfxOn;
  static double get currentVolume => _currentVolume;

  // --- INICIALIZAÇÃO ---
  // Chama isso no main.dart para carregar as preferências antes do app abrir
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isMusicOn = prefs.getBool('music_on') ?? true;
    _isSfxOn = prefs.getBool('sfx_on') ?? true;
    _currentVolume = prefs.getDouble('volume') ?? 0.5;
    
    // Aplica o volume salvo
    await _bgPlayer.setVolume(_currentVolume);
    await _sfxPlayer.setVolume(_currentVolume);
  }

  // --- MÚSICA DE FUNDO ---
  static Future<void> playBackgroundMusic() async {
    if (!_isMusicOn) return;
    try {
      // Define loop infinito
      await _bgPlayer.setReleaseMode(ReleaseMode.loop);
      // Toca (certifique-se que o arquivo existe em assets/audio/bg_music.mp3)
      await _bgPlayer.play(AssetSource('audio/bg_music.mp3'));
    } catch (e) {
      print("Erro ao tocar música: $e");
    }
  }

  static Future<void> stopBackgroundMusic() async {
    await _bgPlayer.stop();
  }

  static Future<void> toggleMusic(bool status) async {
    _isMusicOn = status;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('music_on', status);
    
    if (_isMusicOn) {
      playBackgroundMusic();
    } else {
      stopBackgroundMusic();
    }
  }

  // --- EFEITOS SONOROS (SFX) ---
  static Future<void> toggleSfx(bool status) async {
    _isSfxOn = status;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sfx_on', status);
  }

  static void playCorrect() => _playSfx('audio/correct.mp3');
  static void playWrong() => _playSfx('audio/wrong.mp3');
  static void playWin() => _playSfx('audio/win.wav');

  static void _playSfx(String path) async {
    if (!_isSfxOn) return;
    try {
      // Para o som anterior se houver (opcional, evita sobreposição barulhenta)
      await _sfxPlayer.stop(); 
      await _sfxPlayer.play(AssetSource(path));
    } catch (e) {
      print("Erro no SFX: $e");
    }
  }

  // --- VOLUME GLOBAL ---
  static Future<void> setVolume(double value) async {
    _currentVolume = value;
    await _bgPlayer.setVolume(value);
    await _sfxPlayer.setVolume(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('volume', value);
  }
}