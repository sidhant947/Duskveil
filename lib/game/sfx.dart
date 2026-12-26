import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

enum SfxKind {
  jump,
  doubleJump,
  coin,
  slash,
  stomp,
  bounce,
  key,
  shield,
  hurt,
  clear,
}

class RetroSfx {
  static final Map<SfxKind, Uint8List> _bank = {};
  static AudioPlayer? _player;
  static bool muted = false;

  static void init() {
    if (_bank.isNotEmpty) return;
    _bank[SfxKind.jump] = _buildTone(260, 520, 0.08, square: true);
    _bank[SfxKind.doubleJump] = _buildTone(390, 740, 0.09, square: true);
    _bank[SfxKind.coin] = _buildTone(880, 1320, 0.08, square: true);
    _bank[SfxKind.slash] = _buildTone(420, 140, 0.07, noise: true);
    _bank[SfxKind.stomp] = _buildTone(220, 95, 0.09, square: true);
    _bank[SfxKind.bounce] = _buildTone(240, 680, 0.13, square: false);
    _bank[SfxKind.key] = _buildTone(660, 1320, 0.16, square: true);
    _bank[SfxKind.shield] = _buildTone(520, 980, 0.14, square: false);
    _bank[SfxKind.hurt] = _buildTone(190, 70, 0.18, noise: true);
    _bank[SfxKind.clear] = _buildTone(523, 1046, 0.24, square: true);
  }

  static void play(SfxKind kind) {
    if (muted) return;
    init();
    final bytes = _bank[kind];
    if (bytes == null) return;
    try {
      _player ??= AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      _player!.play(BytesSource(bytes), volume: 0.35);
    } catch (_) {}
  }

  static Uint8List _buildTone(
    double f0,
    double f1,
    double seconds, {
    bool square = true,
    bool noise = false,
  }) {
    const sampleRate = 22050;
    final count = (sampleRate * seconds).round();
    final dataLen = count * 2;
    final out = ByteData(44 + dataLen);

    void writeStr(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        out.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    out.setUint32(4, 36 + dataLen, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    out.setUint32(16, 16, Endian.little);
    out.setUint16(20, 1, Endian.little);
    out.setUint16(22, 1, Endian.little);
    out.setUint32(24, sampleRate, Endian.little);
    out.setUint32(28, sampleRate * 2, Endian.little);
    out.setUint16(32, 2, Endian.little);
    out.setUint16(34, 16, Endian.little);
    writeStr(36, 'data');
    out.setUint32(40, dataLen, Endian.little);

    final rng = Random(42);
    var phase = 0.0;
    for (var i = 0; i < count; i++) {
      final t = i / count;
      final env = (1.0 - t) * (1.0 - t);
      final freq = f0 + (f1 - f0) * t;
      phase += 2 * pi * freq / sampleRate;
      double sample;
      if (noise) {
        sample = (rng.nextDouble() * 2 - 1) * 0.6 + (sin(phase) > 0 ? 0.4 : -0.4);
      } else if (square) {
        sample = sin(phase) >= 0 ? 1.0 : -1.0;
      } else {
        sample = sin(phase);
      }
      final pcm = (sample * env * 22000).round().clamp(-32767, 32767);
      out.setInt16(44 + i * 2, pcm, Endian.little);
    }

    return out.buffer.asUint8List();
  }
}
