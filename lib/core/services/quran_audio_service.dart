import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../../features/quran/domain/entities/ayah.dart';

/// Streams Quran recitation audio (everyayah.com, Alafasy 128kbps)
/// keyed by the global ayah number.
class QuranAudioService {
  QuranAudioService._();

  static final QuranAudioService instance = QuranAudioService._();

  static const String _baseUrl =
      'https://everyayah.com/data/Alafasy_128kbps';

  final AudioPlayer _player = AudioPlayer();

  /// Global ayah number currently loaded/playing, null when idle.
  final ValueNotifier<int?> playingAyahNumber = ValueNotifier<int?>(null);
  final ValueNotifier<bool> isPlaying = ValueNotifier<bool>(false);

  QuranAudioService() {
    _player.onPlayerStateChanged.listen((state) {
      isPlaying.value = state == PlayerState.playing;
      if (state == PlayerState.completed || state == PlayerState.stopped) {
        playingAyahNumber.value = null;
      }
    });
  }

  String _urlFor(int globalAyahNumber) =>
      '$_baseUrl/${globalAyahNumber.toString().padLeft(4, '0')}.mp3';

  Future<void> playAyah(Ayah ayah) => playAyahNumber(ayah.number);

  Future<void> playAyahNumber(int globalAyahNumber) async {
    if (globalAyahNumber <= 0) return;
    if (playingAyahNumber.value == globalAyahNumber &&
        isPlaying.value) {
      await _player.pause();
      return;
    }
    playingAyahNumber.value = globalAyahNumber;
    await _player.stop();
    await _player.play(
      UrlSource(_urlFor(globalAyahNumber)),
      volume: 1.0,
    );
  }

  Future<void> stop() async {
    await _player.stop();
    playingAyahNumber.value = null;
    isPlaying.value = false;
  }

  void dispose() {
    _player.dispose();
  }
}
