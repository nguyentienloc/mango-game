import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/profile/names.dart';
import 'package:xoai_castle/core/profile/profile_store.dart';
import 'package:xoai_castle/core/voice/voice_service.dart';
import 'package:xoai_castle/features/games/balloon/balloon_screen.dart';
import 'package:xoai_castle/features/games/coloring/coloring_screen.dart';
import 'package:xoai_castle/features/games/compare/compare_cards.dart';
import 'package:xoai_castle/features/games/compare/compare_screen.dart';
import 'package:xoai_castle/features/games/letter_game_spec.dart';
import 'package:xoai_castle/features/games/memory/memory_screen.dart';
import 'package:xoai_castle/features/games/talk/talk_screen.dart';
import 'package:xoai_castle/features/games/trace/trace_screen.dart';
import 'package:xoai_castle/features/games/vocab/vocab_screen.dart';
import 'package:xoai_castle/features/home/home_screen.dart';
import 'package:xoai_castle/features/parent/parent_screen.dart';
import 'package:xoai_castle/shared/character_view.dart';
import 'package:xoai_castle/shared/prompt_help.dart';

import '../support/fakes.dart';
import '../support/test_app.dart';

/// Parent setting "Elsa nói tiếng Anh": English only, Vietnamese when the child is stuck.
void main() {
  late ContentBundle content;
  setUpAll(() async => content = await ContentRepository(FileContentSource('content')).load());

  List<String> vi(FakeTts tts) => [for (final s in tts.spoken) if (s.lang == 'vi') s.text];
  List<String> en(FakeTts tts) => [for (final s in tts.spoken) if (s.lang == 'en') s.text];

  Future<FakeTts> open(WidgetTester tester, Widget home, {EnglishLevel level = EnglishLevel.englishWithHelp}) async {
    final tts = FakeTts();
    await tester.pumpWidget(testApp(content: content, tts: tts, home: home, englishLevel: level));
    await tester.pump(const Duration(seconds: 1));
    return tts;
  }

  test('every Vietnamese line has an English version, except the ones that teach Vietnamese or explain', () {
    final without = {
      for (final p in content.phrases.values)
        if (p.en == null && p.allParts.any((x) => x.lang == 'vi')) p.id,
    };
    expect(without.where((id) => !id.startsWith('vi_') && !id.startsWith('game_vi_')), ['vocab_hint']);
    for (final p in content.phrases.values) {
      for (final part in p.en ?? const <PhrasePart>[]) {
        expect(part.lang, 'en');
      }
    }
  });

  test('help adds the meaning after the English; lines that teach Vietnamese never change', () async {
    final tts = FakeTts();
    final v = VoiceService(
      tts: tts,
      phrases: content.phrases,
      names: const Names(en: 'An', vi: 'Xoài'),
      englishLevel: EnglishLevel.englishWithHelp,
    );
    await v.say('memory_prompt');
    expect(tts.texts, ['Find two cards that match!']);
    tts.spoken.clear();
    await v.sayWithHelp('memory_prompt');
    expect(tts.texts, ['Find two cards that match!', 'Tìm hai thẻ giống nhau nào!']);
    expect(v.hasHelp('vi_trace_prompt'), isFalse);
    expect(v.utterance('vi_trace_prompt', vars: {'spoken': 'bờ'}).spokenText, 'Mình cùng viết chữ bờ nào!');
    v.englishLevel = EnglishLevel.bilingual;
    expect(v.hasHelp('memory_prompt'), isFalse);
    expect(v.utterance('memory_prompt', help: true).spokenText, 'Tìm hai thẻ giống nhau nào!');
  });

  testWidgets('home greets and names the games in English', (tester) async {
    final tts = await open(tester, const HomeScreen());
    expect(tts.texts, ['Hello An! What shall we play today?']);
  });

  for (final (name, screen) in <(String, Widget)>[
    ('vocab', const VocabScreen()),
    ('balloon', const BalloonScreen()),
    ('compare', const CompareScreen()),
    ('memory', const MemoryScreen()),
    ('trace', const TraceScreen()),
    ('numbers', const TraceScreen(spec: LetterGameSpec.traceNumbers)),
  ]) {
    testWidgets('$name: English only, then Vietnamese once after 8 s without a touch', (tester) async {
      final tts = await open(tester, screen);
      expect(en(tts), isNotEmpty);
      expect(vi(tts), isEmpty);
      await tester.pump(const Duration(seconds: 6));
      expect(vi(tts), isEmpty);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 1));
      expect(vi(tts), isNotEmpty);
      final said = tts.spoken.length;
      await tester.pump(const Duration(seconds: 30));
      expect(tts.spoken, hasLength(said), reason: 'once per question');
    });

    testWidgets('$name: touching Elsa gives the meaning at once', (tester) async {
      final tts = await open(tester, screen);
      await tester.tap(find.byWidgetPredicate((w) => w is CharacterView && w.id == 'elsa'));
      await tester.pump(const Duration(seconds: 1));
      expect(vi(tts), isNotEmpty);
    });
  }

  testWidgets('a touch starts the 8 seconds over', (tester) async {
    final tts = await open(tester, const MemoryScreen());
    await tester.pump(const Duration(seconds: 6));
    await tester.tapAt(const Offset(2, 2));
    await tester.pump(const Duration(seconds: 6));
    expect(vi(tts), isEmpty);
    await tester.pump(PromptHelp.helpDelay);
    await tester.pump(const Duration(seconds: 1));
    expect(vi(tts), isNotEmpty);
  });

  testWidgets('compare: the first mistake stays in English, the second is explained', (tester) async {
    final tts = await open(tester, const CompareScreen());
    final more = en(tts).single == 'Which side has more?';
    Finder side(String s) => find.byKey(Key('compare-side-$s'));
    final cards = tester.widgetList<PictureCard>(find.byType(PictureCard)).toList();
    final wrong = (cards[0].count > cards[1].count) == more ? 'right' : 'left';
    await tester.tap(side(wrong));
    await tester.pump(const Duration(seconds: 1));
    expect(en(tts).last, 'Try again!');
    expect(vi(tts), isEmpty);
    await tester.tap(side(wrong));
    await tester.pump(const Duration(seconds: 1));
    expect(vi(tts), [more ? 'Bên nào nhiều hơn?' : 'Bên nào ít hơn?']);
  });

  testWidgets('coloring with Elsa: asks in English, explains after 8 s', (tester) async {
    final snowman = content.coloring.firstWhere((p) => p.id == 'snowman');
    final tts = await open(tester, ColoringScreen(page: snowman, saved: const {}, guided: true));
    expect(tts.texts, [startsWith('Color the '), endsWith('!')]);
    await tester.pump(const Duration(seconds: 9));
    await tester.pump(const Duration(seconds: 1));
    expect(vi(tts), containsAllInOrder(['Tô', 'màu', 'nào!']));
  });

  testWidgets('talk: the question is explained when the child stays quiet, and the button when nothing was heard',
      (tester) async {
    final tts = await open(tester, const TalkScreen());
    expect(vi(tts), isEmpty);
    expect(en(tts).last, 'Hold the button and talk!');
    await tester.pump(const Duration(seconds: 9));
    await tester.pump(const Duration(seconds: 1));
    final asked = content.conversation.firstWhere((i) => i.question.replaceAll('{name_en}', 'An') == en(tts).first);
    expect(vi(tts), [asked.questionVi.replaceAll('{name_vi}', 'Xoài')]);
    final g = await tester.startGesture(tester.getCenter(find.byKey(const Key('mic-button'))));
    await tester.pump(const Duration(milliseconds: 100));
    await g.up();
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(vi(tts).last, 'Bấm giữ nút micro rồi nói nha!');
  });

  testWidgets('the Vietnamese letter games stay in Vietnamese', (tester) async {
    final tts = await open(tester, const TraceScreen(spec: LetterGameSpec.traceVi));
    expect(en(tts), isEmpty);
    expect(vi(tts), hasLength(1));
    await tester.pump(const Duration(seconds: 20));
    expect(tts.spoken, hasLength(1));
  });

  testWidgets('bilingual: nothing is repeated by itself', (tester) async {
    final tts = await open(tester, const MemoryScreen(), level: EnglishLevel.bilingual);
    await tester.pump(const Duration(seconds: 20));
    expect(tts.texts, ['Tìm hai thẻ giống nhau nào!']);
  });

  testWidgets('the parent switch is saved and applies at once', (tester) async {
    final tts = FakeTts();
    final profile = MemoryProfileStore(level: EnglishLevel.englishWithHelp);
    await tester.pumpWidget(testApp(
      content: content,
      tts: tts,
      home: const ParentScreen(),
      profile: profile,
      englishLevel: EnglishLevel.englishWithHelp,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('parent-english')));
    await tester.pumpAndSettle();
    expect(profile.level, EnglishLevel.bilingual);
    expect(tts.texts.last, 'Chào Xoài! Hôm nay mình chơi gì nào?');
    await tester.tap(find.byKey(const Key('parent-english')));
    await tester.pumpAndSettle();
    expect(profile.level, EnglishLevel.englishWithHelp);
    expect(tts.texts.last, 'Hello An! What shall we play today?');
  });
}
