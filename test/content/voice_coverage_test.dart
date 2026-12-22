import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/profile/names.dart';
import 'package:xoai_castle/core/voice/utterance.dart';
import 'package:xoai_castle/core/voice/utterances.dart';

/// Every fixed, vocabulary, trace and balloon utterance must have a generated clip before release.
/// Clips bake in the default names from profile_defaults.json; if names ever become
/// editable, regenerate the clips.
void main() {
  test('every part of every fixed, vocabulary, trace, balloon, Vietnamese-letter, number-tracing, tone-mark, compare, memory and coloring utterance has a generated clip', () async {
    final content = await ContentRepository(FileContentSource('content')).load();
    final defaults = content.profileDefaults;
    final names = Names(en: defaults.nameEn, vi: defaults.nameVi);
    final planned = enumerateUtterances(content, names, styles: const [SpeechStyle.bilingual]);
    final clips = (jsonDecode(File('content/audio/index.json').readAsStringSync())['clips'] as Map).cast<String, String>();

    bool hasPart(UtterancePart part) {
      final file = clips[part.key];
      return file != null && File('content/audio/$file').existsSync();
    }

    final missing = {
      // In every style: bilingual, English, and English with Vietnamese help.
      for (final p in enumerateUtterances(content, names))
        for (final part in p.utterance.parts)
          if (!hasPart(part)) part.key,
    };
    expect(planned.where((p) => p.kind == UtteranceKind.balloon), isNotEmpty);
    // 18 questions + 18 model answers, all spoken by the talk game (the two "What's this?" share
    // one clip); talk is a required kind.
    expect(planned.where((p) => p.kind == UtteranceKind.talk), hasLength(content.conversation.length * 2 - 1));
    expect(content.conversation, hasLength(18));
    expect(planned.where((p) => p.kind == UtteranceKind.viLetters), hasLength(29 * 6));
    // Number tracing: prompt + done for 0..99; a required kind.
    expect(planned.where((p) => p.kind == UtteranceKind.traceNumbers), hasLength(100 * 2));
    // Tone marks: a prompt per tone and a done line per tone and base; a required kind.
    expect(planned.where((p) => p.kind == UtteranceKind.viTones), hasLength(5 + 5 * 5));
    // Compare: {a} and {b} each over the range with the other fixed; a required kind.
    expect(planned.where((p) => p.kind == UtteranceKind.compare), hasLength(2 * 19 + 4 * 199));
    // Memory: each vocabulary word on its own; a required kind.
    expect(planned.where((p) => p.kind == UtteranceKind.memory), hasLength(content.vocab.length));
    // Coloring: the 10 crayons, a request and a praise per region, a request per colour; a required kind.
    expect(planned.where((p) => p.kind == UtteranceKind.coloring), isNotEmpty);
    expect(missing, isEmpty, reason: 'Run: dart run tool/gen_voice.dart');
  });

  test('numbers 0..999 are a required kind: each has a clip for its number part', () async {
    final content = await ContentRepository(FileContentSource('content')).load();
    final defaults = content.profileDefaults;
    final planned = enumerateUtterances(content, Names(en: defaults.nameEn, vi: defaults.nameVi));
    final numbers = planned.where((p) => p.kind == UtteranceKind.numbers).toList();
    // Bilingual, English, and English with help.
    expect(numbers, hasLength(3000));
    final clips = (jsonDecode(File('content/audio/index.json').readAsStringSync())['clips'] as Map).cast<String, String>();
    final missing = [
      for (final p in numbers)
        for (final part in p.utterance.parts)
          if (clips[part.key] == null || !File('content/audio/${clips[part.key]}').existsSync()) part.key,
    ];
    expect(missing.toSet(), isEmpty, reason: 'Run: dart run tool/gen_voice.dart --allow-api');
  });
}
