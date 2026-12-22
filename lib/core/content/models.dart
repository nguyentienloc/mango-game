import 'dart:convert';

import '../../features/story/story_models.dart';
import 'coloring.dart';
import 'strokes.dart';

class LetterItem {
  const LetterItem({
    required this.char,
    this.exampleWord = '',
    this.exampleEmoji,
    this.exampleImage,
    this.spoken,
    this.strokes = const [],
  });

  factory LetterItem.fromJson(Map<String, dynamic> json) {
    // Vietnamese letters carry a spoken name instead of an example word.
    final example = json['example'] as Map<String, dynamic>?;
    return LetterItem(
      char: json['char'] as String,
      exampleWord: example?['word'] as String? ?? '',
      exampleEmoji: example?['emoji'] as String?,
      exampleImage: example?['image'] as String?,
      spoken: json['spoken'] as String?,
      strokes: [for (final s in (json['strokes'] as List? ?? const [])) Stroke.fromJson(s as List)],
    );
  }

  final String char;
  final String exampleWord;
  final String? exampleEmoji;
  final String? exampleImage;

  /// How the letter is said aloud (letters_vi only), e.g. "bờ" for B.
  final String? spoken;
  final List<Stroke> strokes;

  String get lower => char.toLowerCase();
}

/// A Vietnamese tone mark to trace (packs/tones.json): [id] keys its progress
/// (`sac`), [name] is said (`sắc`) and [mark] shown on the done card (`´`).
class ToneItem {
  const ToneItem({required this.id, required this.name, required this.mark, this.strokes = const []});

  factory ToneItem.fromJson(Map<String, dynamic> json) => ToneItem(
        id: json['id'] as String,
        name: json['name'] as String,
        mark: json['mark'] as String,
        strokes: [for (final s in json['strokes'] as List) Stroke.fromJson(s as List)],
      );

  final String id;
  final String name;
  final String mark;
  final List<Stroke> strokes;
}

class PhrasePart {
  const PhrasePart(this.lang, this.text);

  final String lang;
  final String text;
}

/// How a phrase is said.
enum SpeechStyle {
  /// As written: Vietnamese, English or both.
  bilingual,

  /// In English only (phrases without an English version stay as written).
  english,

  /// In English, then what it means in Vietnamese.
  englishWithHelp,
}

class Phrase {
  const Phrase({
    required this.id,
    required String lang,
    required String text,
    required this.group,
    this.priority = false,
    this.en,
    this.help,
  })
      : _lang = lang,
        _text = text,
        _parts = null;

  const Phrase.multi({
    required this.id,
    required List<PhrasePart> parts,
    required this.group,
    this.priority = false,
    this.en,
    this.help,
  })
      : _lang = null,
        _text = null,
        _parts = parts;

  factory Phrase.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final group = json['group'] as String;
    final priority = json['priority'] as bool? ?? false;
    List<PhrasePart>? partList(Object? list) => list == null
        ? null
        : [
            for (final p in list as List) PhrasePart((p as Map<String, dynamic>)['lang'] as String, p['text'] as String),
          ];
    final parts = partList(json['parts']);
    final help = partList(json['help']);
    final en = switch (json['en']) {
      null => null,
      final String text => [PhrasePart('en', text)],
      final List<dynamic> texts => [for (final t in texts) PhrasePart('en', t as String)],
      final other => throw FormatException('phrase $id: "en" is $other'),
    };
    if (parts != null) {
      return Phrase.multi(id: id, group: group, priority: priority, parts: parts, en: en, help: help);
    }
    return Phrase(id: id, lang: json['lang'] as String, text: json['text'] as String, group: group, priority: priority, en: en, help: help);
  }

  final String id;
  final String group;
  final bool priority;

  /// The English version of a phrase that holds Vietnamese. Null: it is always said as written
  /// (already English, or it teaches Vietnamese).
  final List<PhrasePart>? en;

  /// What an English phrase means, in Vietnamese. Phrases with an [en] version need none:
  /// their own text is the explanation.
  final List<PhrasePart>? help;
  final String? _lang;
  final String? _text;
  final List<PhrasePart>? _parts;

  List<PhrasePart> get allParts => _parts ?? [PhrasePart(_lang!, _text!)];

  /// Vietnamese that explains the English version; null when there is nothing to explain.
  List<PhrasePart>? get helpParts => help ?? (en == null ? null : allParts);

  List<PhrasePart> partsFor(SpeechStyle style) => switch (style) {
    SpeechStyle.bilingual => allParts,
    SpeechStyle.english => en ?? allParts,
    SpeechStyle.englishWithHelp => [...en ?? allParts, ...?helpParts],
  };
}

class CastleLevel {
  const CastleLevel({required this.level, required this.snowflakes, this.friend});

  factory CastleLevel.fromJson(Map<String, dynamic> json) => CastleLevel(
        level: json['level'] as int,
        snowflakes: json['snowflakes'] as int,
        friend: json['friend'] as String?,
      );

  final int level;
  final int snowflakes;
  final String? friend;
}

class CharacterDef {
  const CharacterDef({required this.id, required this.name, required this.emoji, this.image});

  factory CharacterDef.fromJson(String id, Map<String, dynamic> json) => CharacterDef(
        id: id,
        name: json['name'] as String,
        emoji: json['emoji'] as String,
        image: json['image'] as String?,
      );

  final String id;
  final String name;
  final String emoji;
  final String? image;
}

class ProfileDefaults {
  const ProfileDefaults({required this.nameEn, required this.nameVi, required this.dailyLimitMin});

  factory ProfileDefaults.fromJson(Map<String, dynamic> json) => ProfileDefaults(
        nameEn: json['name_en'] as String,
        nameVi: json['name_vi'] as String,
        dailyLimitMin: json['daily_limit_min'] as int,
      );

  final String nameEn;
  final String nameVi;
  final int dailyLimitMin;
}

class VocabItem {
  const VocabItem({required this.id, required this.word, required this.vi, required this.emoji, required this.topic, this.image});

  factory VocabItem.fromJson(Map<String, dynamic> json, String topic) => VocabItem(
        id: json['id'] as String,
        word: json['word'] as String,
        vi: json['vi'] as String,
        emoji: json['emoji'] as String,
        image: json['image'] as String?,
        topic: topic,
      );

  final String id;
  final String word;
  final String vi;
  final String emoji;
  final String? image;
  final String topic;
}

/// One question Elsa asks in the talk game, with the words that count as an
/// answer. `{name_en}` in [question] and [model] is the child's English name,
/// filled in when the line is spoken.
class ConversationItem {
  const ConversationItem({
    required this.id,
    required this.question,
    this.questionVi = '',
    required this.model,
    required this.accept,
    this.aliases = const {},
    this.image,
    this.emojiRow,
  });

  factory ConversationItem.fromJson(Map<String, dynamic> json) => ConversationItem(
        id: json['id'] as String,
        question: json['question'] as String,
        questionVi: json['question_vi'] as String? ?? '',
        model: json['model'] as String,
        accept: [
          for (final group in json['accept'] as List) [for (final w in group as List) w as String],
        ],
        aliases: {
          for (final e in (json['aliases'] as Map<String, dynamic>? ?? const {}).entries)
            e.key: [for (final a in e.value as List) a as String],
        },
        image: json['image'] as String?,
        emojiRow: json['emojiRow'] as String?,
      );

  final String id;
  final String question;

  /// [question] in Vietnamese, for a child who did not understand it.
  final String questionVi;

  /// What Elsa says for the child to repeat.
  final String model;

  /// An answer is right if every word of at least one group is heard.
  final List<List<String>> accept;

  /// Words the speech recogniser often hears instead of an accepted word.
  final Map<String, List<String>> aliases;

  /// Id of a vocabulary word whose picture is shown with the question, e.g. `christmas_tree`.
  final String? image;

  /// Emojis shown with the question instead of a picture, e.g. `⭐⭐⭐`.
  final String? emojiRow;
}

class ContentBundle {
  const ContentBundle({
    required this.lettersEn,
    required this.lettersVi,
    required this.digits,
    this.tones = const [],
    required this.phrases,
    required this.castle,
    required this.characters,
    required this.profileDefaults,
    required this.vocab,
    this.conversation = const [],
    this.stories = const [],
    this.coloring = const [],
  });

  /// Builds a bundle from already-validated files (paths relative to content/).
  factory ContentBundle.fromFiles(Map<String, String> files) {
    Map<String, dynamic> read(String path) => jsonDecode(files[path]!) as Map<String, dynamic>;
    final characters = read('characters.json')['items'] as Map<String, dynamic>;
    final manifest = read('manifest.json');
    final vocab = [
      for (final name in (manifest['packs'] as Map<String, dynamic>).keys)
        if (name.startsWith('vocab_'))
          for (final j in read('packs/$name.json')['items'] as List)
            VocabItem.fromJson(j as Map<String, dynamic>, name.substring('vocab_'.length)),
    ];
    return ContentBundle(
      lettersEn: [
        for (final j in read('packs/letters_en.json')['items'] as List) LetterItem.fromJson(j as Map<String, dynamic>),
      ],
      lettersVi: [
        for (final j in read('packs/letters_vi.json')['items'] as List) LetterItem.fromJson(j as Map<String, dynamic>),
      ],
      digits: [
        for (final j in read('packs/digits.json')['items'] as List) LetterItem.fromJson(j as Map<String, dynamic>),
      ],
      tones: [
        for (final j in read('packs/tones.json')['items'] as List) ToneItem.fromJson(j as Map<String, dynamic>),
      ],
      phrases: {
        for (final j in read('phrases.json')['items'] as List)
          (j as Map<String, dynamic>)['id'] as String: Phrase.fromJson(j),
      },
      castle: [
        for (final j in read('castle.json')['items'] as List) CastleLevel.fromJson(j as Map<String, dynamic>),
      ],
      characters: {
        for (final e in characters.entries) e.key: CharacterDef.fromJson(e.key, e.value as Map<String, dynamic>),
      },
      profileDefaults: ProfileDefaults.fromJson(read('profile_defaults.json')),
      vocab: vocab,
      conversation: [
        for (final j in read('packs/conversation.json')['items'] as List) ConversationItem.fromJson(j as Map<String, dynamic>),
      ],
      stories: [
        for (final j in read('packs/stories.json')['items'] as List) Story.fromJson(j as Map<String, dynamic>),
      ],
      coloring: [
        for (final j in read('packs/coloring.json')['items'] as List) ColoringPage.fromJson(j as Map<String, dynamic>),
      ],
    );
  }

  final List<LetterItem> lettersEn;
  final List<LetterItem> lettersVi;

  /// The ten digits "0"–"9" with their tracing strokes (no example).
  final List<LetterItem> digits;

  /// The five tone marks sắc, huyền, hỏi, ngã, nặng, in that order.
  final List<ToneItem> tones;
  final Map<String, Phrase> phrases;
  final List<CastleLevel> castle;
  final Map<String, CharacterDef> characters;
  final ProfileDefaults profileDefaults;
  final List<VocabItem> vocab;
  final List<ConversationItem> conversation;

  /// The bundled YouTube stories; may be empty.
  final List<Story> stories;

  /// The pictures of the coloring game, in picker order.
  final List<ColoringPage> coloring;
}
