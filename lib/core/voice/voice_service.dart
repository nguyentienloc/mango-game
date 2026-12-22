import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../content/models.dart';
import '../profile/names.dart';
import '../profile/profile_store.dart';
import 'clip_library.dart';
import 'clip_player.dart';
import 'tts_engine.dart';
import 'utterance.dart';

/// Single entry point for everything the game says out loud.
///
/// Elsa has ONE voice: the recorded clips. The device voice (TTS) sounds like
/// somebody else, so it never stands in for a single missing or failed clip; it
/// only takes over completely when clips cannot be played at all.
class VoiceService {
  VoiceService({
    required TtsEngine tts,
    required Map<String, Phrase> phrases,
    required Names names,
    ClipLibrary clips = ClipLibrary.empty,
    ClipPlayer? player,
    this.speeds = const VoiceSpeeds(),
    this.englishLevel = EnglishLevel.bilingual,
    Random? random,
  }) : _tts = tts,
       _clips = clips,
       _player = player,
       _phrases = phrases,
       _names = names,
       _random = random ?? Random();

  final TtsEngine _tts;
  final Map<String, Phrase> _phrases;
  final Names _names;
  final ClipLibrary _clips;
  final ClipPlayer? _player;
  final Random _random;
  int _generation = 0;

  /// Speech speed per language; can be changed at any time, applies from the next part.
  VoiceSpeeds speeds;

  /// How much English Elsa speaks; can be changed at any time, applies from the next phrase.
  EnglishLevel englishLevel;

  SpeechStyle _style({bool help = false}) => switch (englishLevel) {
    EnglishLevel.bilingual => SpeechStyle.bilingual,
    EnglishLevel.englishWithHelp => help ? SpeechStyle.englishWithHelp : SpeechStyle.english,
  };

  /// Whether [phraseId] is now said in English only, with a Vietnamese meaning kept back
  /// for a child who needs it (see [sayWithHelp]).
  bool hasHelp(String phraseId) =>
      englishLevel == EnglishLevel.englishWithHelp && _phrases[phraseId]?.helpParts != null;

  String render(String template, [Map<String, String> vars = const {}]) => renderTemplate(template, _names, vars);

  Future<void> say(String phraseId, {Map<String, String> vars = const {}}) => _play(utterance(phraseId, vars: vars));

  /// Like [say], but English is followed by its meaning in Vietnamese: for a child who is
  /// stuck or asks again.
  Future<void> sayWithHelp(String phraseId, {Map<String, String> vars = const {}}) =>
      _play(utterance(phraseId, vars: vars, help: true));

  Future<void> sayGroup(String group, {Map<String, String> vars = const {}}) {
    final options = _phrases.values.where((p) => p.group == group).toList();
    if (options.isEmpty) throw ArgumentError.value(group, 'group', 'Không có nhóm câu này');
    return _play(buildUtterance(options[_random.nextInt(options.length)], _names, vars, style: _style()));
  }

  /// What would be spoken for [phraseId], with names and [vars] filled in.
  Utterance utterance(String phraseId, {Map<String, String> vars = const {}, bool help = false}) {
    final phrase = _phrases[phraseId];
    if (phrase == null) throw ArgumentError.value(phraseId, 'phraseId', 'Không có câu này');
    return buildUtterance(phrase, _names, vars, style: _style(help: help));
  }

  /// Cuts the current phrase, including any parts not yet spoken.
  Future<void> stop() async {
    _generation++;
    await _player?.stop();
    await _tts.stop();
  }

  /// The longest clip is ~3.5 s at speed 1.0 and takes 1/speed times as long
  /// when slowed (0.6 -> ~5.8 s); anything beyond that plus 2 s is a stuck player.
  static Duration _clipTimeout(double speed) =>
      const Duration(seconds: 2) + Duration(milliseconds: (4000 / speed).round());

  /// After this many parts in a row whose clip could not be played, clips are given
  /// up for the rest of the process and the device voice says everything, so a
  /// broken player never leaves the game silent.
  static const _maxClipFailures = 2;
  int _clipFailures = 0;

  /// Whether everything is said with clips (else: everything with the device voice).
  bool get _usesClips => _player != null && _clips.length > 0 && _clipFailures < _maxClipFailures;

  /// Silence between two parts of one utterance.
  static const _partGap = Duration(milliseconds: 60);

  Future<void> _play(Utterance u) async {
    final gen = ++_generation;
    await _tts.stop();
    await _player?.stop();
    for (var i = 0; i < u.parts.length; i++) {
      // A stop() or newer say() may have arrived while the engines were being
      // cut, or while the previous part was playing.
      if (gen != _generation) return;
      if (i > 0) {
        await Future<void>.delayed(_partGap);
        if (gen != _generation) return;
      }
      if (!await _playPart(u.parts[i], gen)) return;
    }
  }

  /// Says one part: its clip, or the device voice when clips are not in use at
  /// all. A missing clip, or one that fails twice, is skipped. False when [gen]
  /// was superseded, so the remaining parts must not play.
  Future<bool> _playPart(UtterancePart part, int gen) async {
    final speed = speeds.forLang(part.lang);
    final player = _player;
    if (!_usesClips || player == null) {
      await _tts.speak(part.text, lang: part.lang, speed: speed);
      return gen == _generation;
    }
    final asset = _clips.assetFor(part);
    if (asset == null) {
      debugPrint('No clip for "${part.key}" — skipped');
      return gen == _generation;
    }
    for (var attempt = 1; ; attempt++) {
      try {
        await player.play(asset, speed: speed).timeout(_clipTimeout(speed));
        _clipFailures = 0;
        return gen == _generation;
      } catch (e) {
        debugPrint('Clip failed ($asset, attempt $attempt): $e');
        // A clip cut short by stop()/a newer phrase is not a player fault.
        if (gen != _generation) return false;
        // A timed-out clip may still be playing; don't talk over it.
        await player.stop().catchError((Object _) {});
        if (gen != _generation) return false;
        // Waiting out a stuck clip a second time would only double the silence.
        if (attempt < 2 && e is! TimeoutException) continue;
        _clipFailures++;
        return true;
      }
    }
  }
}
