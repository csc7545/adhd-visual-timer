import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Thin wrapper around [AudioPlayer] for the focus soundscapes.
///
/// Every failure is swallowed and logged: a missing asset (the sound files are
/// not in the repo yet) must never take the timer down with it.
class SoundPlayer {
  AudioPlayer? _player;
  String? _currentAsset;

  AudioPlayer get _ensurePlayer => _player ??= AudioPlayer();

  /// Starts looping [assetPath], or does nothing if it is already playing.
  Future<void> play(String assetPath) async {
    try {
      final AudioPlayer player = _ensurePlayer;
      if (_currentAsset != assetPath) {
        await player.setAsset(assetPath);
        await player.setLoopMode(LoopMode.one);
        await player.setVolume(0.55);
        _currentAsset = assetPath;
      }
      unawaited(player.play());
    } catch (error) {
      debugPrint('Could not play $assetPath: $error');
    }
  }

  /// Pauses playback. Safe to call when nothing is playing.
  Future<void> pause() async {
    final AudioPlayer? player = _player;
    if (player == null) return;
    try {
      await player.pause();
    } catch (error) {
      debugPrint('Could not pause sound: $error');
    }
  }

  Future<void> dispose() async {
    final AudioPlayer? player = _player;
    _player = null;
    _currentAsset = null;
    if (player == null) return;
    try {
      await player.dispose();
    } catch (error) {
      debugPrint('Could not dispose sound player: $error');
    }
  }
}
