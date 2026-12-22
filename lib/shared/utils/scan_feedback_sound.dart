import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Plays the success or error sound for a QR attendance scan.
///
/// Only a newly marked student (`result: "marked"`) plays the success sound.
/// Already marked, invalid, refused, and failed requests play the error sound.
abstract class ScanFeedbackSound {
  /// Shared player used by the QR attendance screens.
  static ScanFeedbackSound instance = AudioScanFeedbackSound();

  /// Plays the success sound when [result] is `marked`, otherwise the error sound.
  Future<void> playForResult(String result);

  /// Plays the error sound.
  Future<void> playError();

  /// Releases audio resources.
  Future<void> dispose();
}

/// [ScanFeedbackSound] backed by the bundled sounds in `assets/sounds/`.
class AudioScanFeedbackSound implements ScanFeedbackSound {
  static const String successAsset = 'sounds/scan_success.wav';
  static const String errorAsset = 'sounds/scan_error.wav';

  AudioPlayer? _player;

  /// Returns true when [result] means the student was marked present now.
  static bool isSuccess(String result) =>
      result.trim().toLowerCase() == 'marked';

  @override
  Future<void> playForResult(String result) {
    return isSuccess(result) ? _play(successAsset) : playError();
  }

  @override
  Future<void> playError() => _play(errorAsset);

  Future<void> _play(String asset) async {
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource(asset), mode: PlayerMode.lowLatency);
    } catch (error) {
      // A playback failure must not hide the scan result.
      debugPrint('Scan feedback sound could not play: $error');
    }
  }

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    if (player == null) return;
    try {
      await player.dispose();
    } catch (error) {
      debugPrint('Scan feedback sound could not be released: $error');
    }
  }
}
