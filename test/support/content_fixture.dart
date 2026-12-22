import 'dart:convert';

import 'package:xoai_castle/core/content/content_validator.dart';

Map<String, String> validFiles() => {
      'manifest.json': jsonEncode({
        'schema': 1,
        'packs': {'letters_en': 1, 'letters_vi': 1, 'digits': 1, 'tones': 1, 'conversation': 1, 'stories': 1, 'coloring': 1, 'vocab_animals': 1},
        'files': {'phrases': 1, 'castle': 1, 'characters': 1, 'profile_defaults': 1},
      }),
      'packs/letters_en.json': jsonEncode({
        'id': 'letters_en',
        'version': 1,
        'items': [
          {'char': 'A', 'example': {'word': 'Apple', 'emoji': '🍎'}, 'strokes': [[{'line': [[0.5, 0.1], [0.15, 0.9]]}]]},
          {'char': 'B', 'example': {'word': 'Ball', 'emoji': '⚽'}, 'strokes': [[{'line': [[0.25, 0.1], [0.25, 0.9]]}]]},
        ],
      }),
      'packs/letters_vi.json': jsonEncode({
        'id': 'letters_vi',
        'version': 1,
        'items': [
          {'char': 'A', 'spoken': 'a', 'strokes': [[{'line': [[0.5, 0.1], [0.15, 0.9]]}]]},
          {'char': 'Ă', 'spoken': 'á', 'strokes': [[{'line': [[0.5, 0.3], [0.15, 0.9]]}]]},
        ],
      }),
      'packs/digits.json': jsonEncode({
        'id': 'digits',
        'version': 1,
        'items': [
          for (var d = 0; d < 10; d++) {'char': '$d', 'strokes': [[{'line': [[0.5, 0.1], [0.5, 0.9]]}]]},
        ],
      }),
      'packs/tones.json': jsonEncode({
        'id': 'tones',
        'version': 1,
        'items': [
          for (final (id, name, mark) in [('sac', 'sắc', '´'), ('huyen', 'huyền', '`'), ('hoi', 'hỏi', 'ˀ'), ('nga', 'ngã', '~'), ('nang', 'nặng', '.')])
            {'id': id, 'name': name, 'mark': mark, 'strokes': [[{'line': [[0.34, 0.74], [0.66, 0.26]]}]]},
        ],
      }),
      'packs/conversation.json': jsonEncode({
        'id': 'conversation',
        'version': 1,
        'items': [
          {
            'id': 'age',
            'question': 'How old are you?',
            'question_vi': 'Con mấy tuổi rồi?',
            'model': 'I am five.',
            'accept': [['five'], ['4']],
            'aliases': {'five': ['fine']},
          },
          {
            'id': 'hello',
            'question': 'Hello, {name_en}!',
            'question_vi': 'Chào {name_vi}!',
            'model': 'Hello, Elsa!',
            'accept': [['hello']],
          },
        ],
      }),
      'packs/stories.json': jsonEncode({
        'id': 'stories',
        'version': 1,
        'items': [
          {'id': 'yt:aaaaaaaaaaa', 'videoId': 'aaaaaaaaaaa', 'title': 'Tấm Cám', 'topic': 'fairy_vi', 'durationSec': 600},
          {'id': 'yt:bbbbbbbbbbb', 'videoId': 'bbbbbbbbbbb', 'title': 'Frozen story', 'topic': 'princess', 'durationSec': 900},
        ],
      }),
      'packs/coloring.json': jsonEncode({
        'id': 'coloring',
        'version': 1,
        'items': [
          {
            'id': 'snowman',
            'vi': 'Người tuyết',
            'en': 'Snowman',
            'regions': [
              {'id': 'body', 'vi': 'thân', 'en': 'Body', 'shapes': [{'ellipse': [0.5, 0.7, 0.25, 0.2]}]},
              {'id': 'head', 'vi': 'cái đầu', 'en': 'Head', 'shapes': [{'ellipse': [0.5, 0.36, 0.16, 0.15]}]},
              {'id': 'hat', 'vi': 'cái mũ', 'en': 'Hat', 'shapes': [{'rect': [0.3, 0.2, 0.4, 0.05, 0.02]}, {'rect': [0.37, 0.04, 0.26, 0.17]}]},
              {'id': 'nose', 'vi': 'cái mũi', 'en': 'Nose', 'shapes': [{'poly': [[0.5, 0.36], [0.66, 0.39], [0.5, 0.41]]}]},
              {'id': 'eyes', 'vi': 'đôi mắt', 'en': 'Eyes', 'shapes': [{'ellipse': [0.44, 0.31, 0.03, 0.03]}, {'ellipse': [0.56, 0.31, 0.03, 0.03]}]},
              {'id': 'scarf', 'vi': 'cái khăn', 'en': 'Scarf', 'shapes': [{'poly': [[0.32, 0.47], [0.5, 0.5], [0.68, 0.47], [0.6, 0.6], [0.4, 0.6]], 'smooth': true}]},
            ],
            'lines': [[{'arc': [0.5, 0.4, 0.09, 0.06, 20, 140]}]],
          },
        ],
      }),
      'packs/vocab_animals.json': jsonEncode({
        'id': 'vocab_animals',
        'version': 1,
        'title_vi': 'Con vật',
        'items': [
          for (final (id, vi) in [('cat', 'con mèo'), ('dog', 'con chó'), ('lion', 'con sư tử'), ('duck', 'con vịt')])
            {'id': id, 'word': id, 'vi': vi, 'image': 'images/vocab/$id.png', 'emoji': '🐾'},
        ],
      }),
      'phrases.json': jsonEncode({
        'version': 1,
        'items': [
          for (final id in requiredPhraseIds) {'id': id, 'lang': 'vi', 'text': 'Câu $id', 'group': 'g'},
          {'id': 'try_again_vi_1', 'lang': 'vi', 'text': 'Thử lại nha!', 'group': 'try_again'},
        ],
      }),
      'castle.json': jsonEncode({
        'version': 1,
        'items': [
          {'level': 1, 'snowflakes': 0},
          {'level': 2, 'snowflakes': 20, 'friend': 'olaf'},
        ],
      }),
      'characters.json': jsonEncode({
        'version': 1,
        'items': {
          'elsa': {'name': 'Elsa', 'emoji': '👸'},
          'olaf': {'name': 'Olaf', 'emoji': '⛄'},
        },
      }),
      'profile_defaults.json': jsonEncode({'version': 1, 'name_en': 'An', 'name_vi': 'Xoài', 'daily_limit_min': 20}),
    };

Map<String, String> withJson(Map<String, String> files, String path, Object json) =>
    {...files, path: jsonEncode(json)};

Map<String, dynamic> readJson(Map<String, String> files, String path) =>
    jsonDecode(files[path]!) as Map<String, dynamic>;
