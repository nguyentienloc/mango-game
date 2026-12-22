import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/profile/names.dart';
import 'package:xoai_castle/core/profile/profile_store.dart';
import 'package:xoai_castle/core/voice/clip_library.dart';
import 'package:xoai_castle/core/voice/clip_player.dart';
import 'package:xoai_castle/core/voice/voice_service.dart';

import '../../support/fakes.dart';

const phrases = {
  'hello': Phrase(id: 'hello', lang: 'vi', text: 'Chào {name_vi}!', group: 'greet'),
  'find': Phrase(id: 'find', lang: 'en', text: 'Find the letter {letter}, {name_en}!', group: 'instruction'),
  'try_a': Phrase(id: 'try_a', lang: 'en', text: 'Try again!', group: 'try_again'),
  'try_b': Phrase(id: 'try_b', lang: 'vi', text: 'Thử lại nha!', group: 'try_again'),
};

VoiceService voice(FakeTts tts, [int seed = 1]) => VoiceService(
  tts: tts,
  phrases: phrases,
  names: const Names(en: 'An', vi: 'Xoài'),
  random: Random(seed),
);

void main() {
  test('render fills names and vars and keeps unknown placeholders', () {
    final v = voice(FakeTts());
    expect(v.render('Hi {name_en}, {name_vi}, {letter}', {'letter': 'B'}), 'Hi An, Xoài, B');
    expect(v.render('{nope}'), '{nope}');
  });

  test('say stops current speech then speaks the phrase in its language', () async {
    final tts = FakeTts();
    await voice(tts).say('find', vars: {'letter': 'B'});
    expect(tts.calls, ['stop', 'speak']);
    expect(tts.spoken.single, (text: 'Find the letter B, An!', lang: 'en'));
  });

  test('say with Vietnamese phrase uses vi', () async {
    final tts = FakeTts();
    await voice(tts).say('hello');
    expect(tts.spoken.single, (text: 'Chào Xoài!', lang: 'vi'));
  });

  test('say throws for unknown phrase ids', () {
    expect(() => voice(FakeTts()).say('missing'), throwsArgumentError);
  });

  test('sayGroup only picks phrases from the group and varies them', () async {
    final seen = <String>{};
    for (var seed = 0; seed < 20; seed++) {
      final tts = FakeTts();
      await voice(tts, seed).sayGroup('try_again');
      seen.add(tts.texts.single);
    }
    expect(seen, {'Try again!', 'Thử lại nha!'});
  });

  test('sayGroup throws for unknown groups', () {
    expect(() => voice(FakeTts()).sayGroup('nope'), throwsArgumentError);
  });

  test('multi-part phrases speak each part in its own language', () async {
    final tts = FakeTts();
    final v = VoiceService(
      tts: tts,
      phrases: const {
        'correct': Phrase.multi(
          id: 'correct',
          group: 'vocab',
          parts: [PhrasePart('en', '{Word}!'), PhrasePart('vi', '{Vi}!')],
        ),
      },
      names: const Names(en: 'An', vi: 'Xoài'),
    );
    await v.say('correct', vars: {'Word': 'Lion', 'Vi': 'Con sư tử'});
    expect(tts.spoken, [(text: 'Lion!', lang: 'en'), (text: 'Con sư tử!', lang: 'vi')]);
  });

  test('utterance renders names and vars into parts', () {
    final v = voice(FakeTts());
    expect(v.utterance('find', vars: {'letter': 'B'}).key, 'en|Find the letter B, An!');
  });

  test('utterance throws for unknown phrase ids', () {
    expect(() => voice(FakeTts()).utterance('missing'), throwsArgumentError);
  });

  VoiceService twoParts(GatedTts tts) => VoiceService(
    tts: tts,
    phrases: const {
      'two': Phrase.multi(id: 'two', group: 'g', parts: [PhrasePart('en', 'One'), PhrasePart('vi', 'Hai')]),
      'next': Phrase(id: 'next', lang: 'en', text: 'Next', group: 'h'),
    },
    names: const Names(en: 'An', vi: 'Xoài'),
  );

  test('stop while the first part is speaking skips the remaining parts', () async {
    final tts = GatedTts();
    final v = twoParts(tts);
    final done = v.say('two');
    await Future<void>.delayed(Duration.zero);
    expect(tts.texts, ['One']);
    await v.stop();
    await done;
    expect(tts.texts, ['One']);
  });

  test('a new phrase cuts the remaining parts of the previous one', () async {
    final tts = GatedTts();
    final v = twoParts(tts);
    final first = v.say('two');
    await Future<void>.delayed(Duration.zero);
    final second = v.say('next');
    await Future<void>.delayed(Duration.zero);
    tts.release();
    await first;
    await second;
    expect(tts.texts, ['One', 'Next']);
  });

  group('per-part playback', () {
    const phrases = {
      'two': Phrase.multi(id: 'two', group: 'g', parts: [PhrasePart('en', 'One'), PhrasePart('vi', 'Hai')]),
      'next': Phrase(id: 'next', lang: 'en', text: 'Next', group: 'h'),
    };

    VoiceService build(FakeTts tts, ClipPlayer player, String clipsJson) => VoiceService(
      tts: tts,
      phrases: phrases,
      names: const Names(en: 'An', vi: 'Xoài'),
      clips: ClipLibrary.parse(clipsJson),
      player: player,
    );

    test('plays a clip per part, in order', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer();
      await build(tts, player, '{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg"}}').say('two');
      expect(player.played, ['content/audio/one.ogg', 'content/audio/hai.ogg']);
      expect(tts.spoken, isEmpty);
    });

    test('a part without a clip is skipped, never spoken by a second voice', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer();
      await build(tts, player, '{"clips": {"vi|Hai": "hai.ogg"}}').say('two');
      expect(player.played, ['content/audio/hai.ogg']);
      expect(tts.spoken, isEmpty);
    });

    test('a clip that fails once is tried again: no device voice', () async {
      final tts = FakeTts();
      final player = _FlakyPlayer(failures: 1);
      await build(tts, player, '{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg"}}').say('two');
      expect(player.played, ['content/audio/one.ogg', 'content/audio/one.ogg', 'content/audio/hai.ogg']);
      expect(tts.spoken, isEmpty);
    });

    test('a clip that keeps failing is skipped, the next one still plays', () async {
      final tts = FakeTts();
      final player = _FlakyPlayer(failures: 2);
      await build(tts, player, '{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg"}}').say('two');
      expect(player.played.last, 'content/audio/hai.ogg');
      expect(tts.spoken, isEmpty);
    });

    testWidgets('stop during the silence between two parts: the second part never plays', (tester) async {
      final tts = FakeTts();
      final player = _GatedClipPlayer();
      final v = build(tts, player, '{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg"}}');
      final done = v.say('two');
      await tester.pump();
      expect(player.played, ['content/audio/one.ogg']);
      player.release();
      await tester.pump(const Duration(milliseconds: 30)); // inside the 60 ms gap
      await v.stop();
      await tester.pump(const Duration(milliseconds: 300));
      await done;
      expect(player.played, ['content/audio/one.ogg']);
      expect(tts.spoken, isEmpty);
    });

    testWidgets('a newer phrase during the silence cuts the remaining part', (tester) async {
      final tts = FakeTts();
      final player = _GatedClipPlayer();
      final v = build(tts, player, '{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg", "en|Next": "next.ogg"}}');
      final first = v.say('two');
      await tester.pump();
      player.release();
      await tester.pump(const Duration(milliseconds: 30));
      final second = v.say('next');
      await tester.pump(const Duration(milliseconds: 300));
      player.release();
      await tester.pump();
      await first;
      await second;
      expect(player.played, ['content/audio/one.ogg', 'content/audio/next.ogg']);
      expect(tts.spoken, isEmpty);
    });

    testWidgets('parts are separated by a 60 ms silence', (tester) async {
      final tts = FakeTts();
      final player = _GatedClipPlayer();
      final v = build(tts, player, '{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg"}}');
      final done = v.say('two');
      await tester.pump();
      player.release();
      await tester.pump(const Duration(milliseconds: 40));
      expect(player.played, hasLength(1));
      await tester.pump(const Duration(milliseconds: 40));
      expect(player.played, hasLength(2));
      player.release();
      await tester.pump();
      await done;
    });
  });

  group('clip circuit breaker', () {
    const phrases = {'hello': Phrase(id: 'hello', lang: 'vi', text: 'Chào {name_vi}!', group: 'greet')};
    final clips = ClipLibrary.parse('{"clips": {"vi|Chào Xoài!": "hello.ogg"}}');

    VoiceService build(FakeTts tts, ClipPlayer player) => VoiceService(
      tts: tts,
      phrases: phrases,
      names: const Names(en: 'An', vi: 'Xoài'),
      clips: clips,
      player: player,
    );

    test('a broken clip player: after 2 lost phrases everything is said by the device voice', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer()..failWith = StateError('decoder');
      final v = build(tts, player);
      for (var i = 0; i < 4; i++) {
        await v.say('hello');
      }
      expect(player.played, hasLength(4), reason: 'two phrases, two tries each');
      expect(tts.texts, ['Chào Xoài!', 'Chào Xoài!']);
    });

    test('a successful clip resets the failure count', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer();
      final v = build(tts, player);
      for (final failure in [StateError('x'), null, StateError('x'), null]) {
        player.failWith = failure;
        await v.say('hello');
      }
      expect(player.played, hasLength(6));
      expect(tts.spoken, isEmpty);
    });

    testWidgets('the clip timeout scales with speed: a 6.5 s clip at 0.6 is not timed out', (tester) async {
      final tts = FakeTts();
      final player = _GatedClipPlayer();
      final v = build(tts, player)..speeds = const VoiceSpeeds(vi: 0.6);
      final done = v.say('hello');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 6500));
      expect(tts.spoken, isEmpty, reason: 'timeout at 0.6 is 2 s + 6.67 s');
      player.release();
      await tester.pump();
      await done;
      expect(tts.spoken, isEmpty);
      expect(player.played, hasLength(1));
      // A genuinely stuck clip is still given up after that long.
      final stuck = v.say('hello');
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      await stuck;
      expect(player.played, hasLength(2), reason: 'a stuck clip is not tried again: that would double the wait');
      expect(tts.spoken, isEmpty);
    });

    testWidgets('clips that never finish time out after 6 s and are given up after 2', (tester) async {
      final tts = FakeTts();
      final player = _NeverEndingClipPlayer();
      final v = build(tts, player);
      for (var i = 0; i < 2; i++) {
        final done = v.say('hello');
        await tester.pump(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 2));
        await done;
        expect(tts.spoken, isEmpty, reason: 'timed out at 6 s: skipped');
      }
      await v.say('hello');
      expect(player.played, hasLength(2));
      expect(tts.spoken, hasLength(1));
    });
  });

  group('pre-generated clips', () {
    const phrases = {
      'hello': Phrase(id: 'hello', lang: 'vi', text: 'Chào {name_vi}!', group: 'greet'),
      'bye': Phrase(id: 'bye', lang: 'en', text: 'Bye!', group: 'greet'),
    };
    final clips = ClipLibrary.parse('{"clips": {"vi|Chào Xoài!": "hello.ogg"}}');

    VoiceService withClips(FakeTts tts, FakeClipPlayer player) => VoiceService(
      tts: tts,
      phrases: phrases,
      names: const Names(en: 'An', vi: 'Xoài'),
      clips: clips,
      player: player,
    );

    test('plays the clip instead of TTS when one exists', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer();
      await withClips(tts, player).say('hello');
      expect(player.played, ['content/audio/hello.ogg']);
      expect(tts.spoken, isEmpty);
    });

    test('with clips in the app, a phrase without one stays silent', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer();
      await withClips(tts, player).say('bye');
      expect(player.played, isEmpty);
      expect(tts.spoken, isEmpty);
    });

    test('an app without any clip, or without a clip player, uses the device voice for everything', () async {
      for (final (lib, player) in [(ClipLibrary.empty, FakeClipPlayer()), (clips, null)]) {
        final tts = FakeTts();
        final v = VoiceService(tts: tts, phrases: phrases, names: const Names(en: 'An', vi: 'Xoài'), clips: lib, player: player);
        await v.say('hello');
        await v.say('bye');
        expect(tts.texts, ['Chào Xoài!', 'Bye!']);
      }
    });

    test('stop stops both the clip player and TTS', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer();
      await withClips(tts, player).stop();
      expect(player.stops, 1);
      expect(tts.calls, contains('stop'));
    });
    test('a clip that fails after being superseded does not fall back to TTS', () async {
      final tts = FakeTts();
      final failing = Completer<void>();
      final player = _HangingClipPlayer(failing.future);
      final v = withClips(tts, player);
      final first = v.say('hello');
      await Future<void>.delayed(Duration.zero);
      await v.stop();
      failing.completeError(StateError('interrupted'));
      await first;
      expect(tts.spoken, isEmpty);
    });
    test('stop while the previous speech is still being cut never starts the clip', () async {
      final tts = _SlowStopTts();
      final player = FakeClipPlayer();
      final v = withClips(tts, player);
      final first = v.say('hello');
      await Future<void>.delayed(Duration.zero);
      final stopping = v.stop();
      tts.release();
      await first;
      await stopping;
      expect(player.played, isEmpty);
      expect(tts.spoken, isEmpty);
    });

    test('a newer say while the first is still being cut plays only the newer clip', () async {
      final tts = _SlowStopTts();
      final player = FakeClipPlayer();
      final both = ClipLibrary.parse('{"clips": {"vi|Chào Xoài!": "hello.ogg", "en|Bye!": "bye.ogg"}}');
      final v = VoiceService(
        tts: tts,
        phrases: phrases,
        names: const Names(en: 'An', vi: 'Xoài'),
        clips: both,
        player: player,
      );
      final first = v.say('hello');
      await Future<void>.delayed(Duration.zero);
      final second = v.say('bye');
      await Future<void>.delayed(Duration.zero);
      tts.release();
      await first;
      await second;
      expect(player.played, ['content/audio/bye.ogg']);
    });
  });
  group('speech speed', () {
    const mixed = {
      'two': Phrase.multi(id: 'two', group: 'g', parts: [PhrasePart('en', 'One'), PhrasePart('vi', 'Hai')]),
    };
    final clips = ClipLibrary.parse('{"clips": {"en|One": "one.ogg", "vi|Hai": "hai.ogg"}}');
    const names = Names(en: 'An', vi: 'Xoài');

    test('default speeds are en 0.85 and vi 1.0', () {
      const s = VoiceSpeeds();
      expect([s.en, s.vi], [0.85, 1.0]);
      expect([s.forLang('en'), s.forLang('vi')], [0.85, 1.0]);
    });

    test('each part of a bilingual phrase plays its clip at its own language speed', () async {
      final player = FakeClipPlayer();
      final v = VoiceService(
        tts: FakeTts(),
        phrases: mixed,
        names: names,
        clips: clips,
        player: player,
        speeds: const VoiceSpeeds(en: 0.7, vi: 1.2),
      );
      await v.say('two');
      expect(player.played, ['content/audio/one.ogg', 'content/audio/hai.ogg']);
      expect(player.speeds, [0.7, 1.2]);
    });

    test('device voice parts get the same per-language speeds', () async {
      final tts = FakeTts();
      final v = VoiceService(tts: tts, phrases: mixed, names: names, speeds: const VoiceSpeeds(en: 0.6, vi: 1.3));
      await v.say('two');
      expect(tts.speeds, [0.6, 1.3]);
    });

    test('once clips are given up, the device voice uses the same speeds', () async {
      final tts = FakeTts();
      final player = FakeClipPlayer()..failWith = StateError('decoder');
      final v = VoiceService(
        tts: tts,
        phrases: mixed,
        names: names,
        clips: clips,
        player: player,
        speeds: const VoiceSpeeds(en: 0.75, vi: 1.1),
      );
      await v.say('two'); // both clips lost: clips are given up
      expect(tts.speeds, isEmpty);
      await v.say('two');
      expect(tts.speeds, [0.75, 1.1]);
    });

    test('speeds can be changed at runtime and apply to the next phrase', () async {
      final tts = FakeTts();
      final v = VoiceService(tts: tts, phrases: mixed, names: names);
      await v.say('two');
      v.speeds = const VoiceSpeeds(en: 1.0, vi: 0.9);
      await v.say('two');
      expect(tts.speeds, [0.85, 1.0, 1.0, 0.9]);
    });

    test('out-of-range values are clamped to 0.6 - 1.3', () {
      final s = const VoiceSpeeds(en: 0.1, vi: 5).clamped();
      expect([s.en, s.vi], [0.6, 1.3]);
      expect(const VoiceSpeeds(en: 0.9, vi: 1.0).clamped(), const VoiceSpeeds(en: 0.9, vi: 1.0));
    });
  });

  group('snowflake count', () {
    const countPhrases = {
      'snowflake_count': Phrase.multi(id: 'snowflake_count', group: 'reward', parts: [
        PhrasePart('vi', '{name_vi} đã kiếm được'),
        PhrasePart('vi', '{count}'),
        PhrasePart('vi', 'bông tuyết rồi, giỏi quá nè!'),
      ]),
    };
    final clips = ClipLibrary.parse(
      '{"clips": {"vi|Xoài đã kiếm được": "a.ogg", "vi|999": "n999.ogg", "vi|bông tuyết rồi, giỏi quá nè!": "z.ogg"}}',
    );

    VoiceService build(List<String> order) => VoiceService(
      tts: _LogTts(order),
      phrases: countPhrases,
      names: const Names(en: 'An', vi: 'Xoài'),
      clips: clips,
      player: _LogPlayer(order),
    );

    test('a count of 999 plays three clips', () async {
      final order = <String>[];
      await build(order).say('snowflake_count', vars: {'count': '999'});
      expect(order, ['clip:content/audio/a.ogg', 'clip:content/audio/n999.ogg', 'clip:content/audio/z.ogg']);
    });
  });
}

class _GatedClipPlayer extends FakeClipPlayer {
  final _pending = <Completer<void>>[];

  void release() {
    for (final c in _pending) {
      if (!c.isCompleted) c.complete();
    }
  }

  @override
  Future<void> play(String assetPath, {double speed = 1.0}) {
    played.add(assetPath);
    final c = Completer<void>();
    _pending.add(c);
    return c.future;
  }
}

class _HangingClipPlayer extends FakeClipPlayer {
  _HangingClipPlayer(this._result);
  final Future<void> _result;

  @override
  Future<void> play(String assetPath, {double speed = 1.0}) {
    played.add(assetPath);
    return _result;
  }
}

/// stop() stays pending until release(), like a slow native engine.
class _SlowStopTts extends FakeTts {
  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<void> stop() async {
    calls.add('stop');
    await _gate.future;
  }
}

class _NeverEndingClipPlayer extends FakeClipPlayer {
  @override
  Future<void> play(String assetPath, {double speed = 1.0}) {
    played.add(assetPath);
    return Completer<void>().future;
  }
}

/// Fails its first [failures] plays, then works.
class _FlakyPlayer extends FakeClipPlayer {
  _FlakyPlayer({required this.failures});
  int failures;

  @override
  Future<void> play(String assetPath, {double speed = 1.0}) async {
    played.add(assetPath);
    if (failures-- > 0) throw StateError('decoder');
  }
}

class _LogTts extends FakeTts {
  _LogTts(this.log);
  final List<String> log;
  @override
  Future<void> speak(String text, {required String lang, double speed = 1.0}) async {
    log.add('tts:$text');
  }
}

class _LogPlayer extends FakeClipPlayer {
  _LogPlayer(this.log);
  final List<String> log;
  @override
  Future<void> play(String assetPath, {double speed = 1.0}) async {
    log.add('clip:$assetPath');
  }
}
