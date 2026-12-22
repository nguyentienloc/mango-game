import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/content_dir.dart';
import 'package:xoai_castle/core/content/content_validator.dart';

import '../../support/content_fixture.dart';

void main() {
  test('valid content has no errors', () {
    expect(validateContent(validFiles()), isEmpty);
  });

  test('missing manifest is reported', () {
    final files = validFiles()..remove('manifest.json');
    expect(validateContent(files), contains('manifest.json: thiếu file'));
  });

  test('invalid JSON is reported', () {
    final files = {...validFiles(), 'castle.json': '{oops'};
    expect(validateContent(files).single, startsWith('castle.json: JSON lỗi'));
  });

  test('version mismatch with manifest is reported', () {
    final castle = readJson(validFiles(), 'castle.json')..['version'] = 2;
    final errors = validateContent(withJson(validFiles(), 'castle.json', castle));
    expect(errors, contains('castle.json: version 2 khác với manifest (1)'));
  });

  test('duplicate letters are reported', () {
    final letters = readJson(validFiles(), 'packs/letters_en.json');
    (letters['items'] as List).add({'char': 'A', 'example': {'word': 'Ant', 'emoji': '🐜'}});
    final errors = validateContent(withJson(validFiles(), 'packs/letters_en.json', letters));
    expect(errors, contains('packs/letters_en.json items[2]: chữ "A" bị trùng'));
  });

  test('letter without emoji or image is reported', () {
    final letters = readJson(validFiles(), 'packs/letters_en.json');
    (letters['items'] as List)[0] = {'char': 'A', 'example': {'word': 'Apple'}};
    final errors = validateContent(withJson(validFiles(), 'packs/letters_en.json', letters));
    expect(errors, contains('packs/letters_en.json items[0]: cần "example.emoji" hoặc "example.image"'));
  });

  test('castle snowflakes must increase', () {
    final castle = readJson(validFiles(), 'castle.json');
    (castle['items'] as List)[1] = {'level': 2, 'snowflakes': 0};
    final errors = validateContent(withJson(validFiles(), 'castle.json', castle));
    expect(errors, contains('castle.json items[1]: "snowflakes" phải tăng dần'));
  });

  test('castle friends must exist in characters', () {
    final characters = readJson(validFiles(), 'characters.json');
    (characters['items'] as Map).remove('olaf');
    final errors = validateContent(withJson(validFiles(), 'characters.json', characters));
    expect(errors, contains('characters.json: thiếu nhân vật "olaf"'));
  });

  test('missing required phrase id is reported', () {
    final phrases = readJson(validFiles(), 'phrases.json');
    (phrases['items'] as List).removeWhere((p) => (p as Map)['id'] == 'error_home');
    final errors = validateContent(withJson(validFiles(), 'phrases.json', phrases));
    expect(errors, contains('phrases.json: thiếu câu bắt buộc "error_home"'));
  });

  test('image references are checked when asset paths are given', () {
    final characters = readJson(validFiles(), 'characters.json');
    (characters['items'] as Map)['elsa'] = {'name': 'Elsa', 'emoji': '👸', 'image': 'characters/elsa.png'};
    final files = withJson(validFiles(), 'characters.json', characters);
    expect(validateContent(files), isEmpty);
    expect(validateContent(files, assetPaths: {}), contains('characters.json elsa: không tìm thấy ảnh "characters/elsa.png"'));
    expect(
      validateContent(files, assetPaths: {'characters/elsa.png', ..._vocabImages}),
      isEmpty,
    );
  });

  test('vocabulary ids must be unique across packs', () {
    final files = validFiles();
    final manifest = readJson(files, 'manifest.json');
    (manifest['packs'] as Map)['vocab_more'] = 1;
    final more = {
      'id': 'vocab_more',
      'version': 1,
      'title_vi': 'Thêm',
      'items': [
        {'id': 'cat', 'word': 'cat', 'vi': 'con mèo', 'image': 'images/vocab/cat.png', 'emoji': '🐱'},
      ],
    };
    final errors = validateContent(withJson(withJson(files, 'manifest.json', manifest), 'packs/vocab_more.json', more));
    expect(errors, contains('packs/vocab_more.json items[0]: id "cat" đã có ở gói khác'));
  });

  test('vocabulary items need word, vi and emoji', () {
    final pack = readJson(validFiles(), 'packs/vocab_animals.json');
    (pack['items'] as List)[0] = {'id': 'cat', 'word': 'cat', 'image': 'images/vocab/cat.png'};
    final errors = validateContent(withJson(validFiles(), 'packs/vocab_animals.json', pack));
    expect(errors, containsAll([
      'packs/vocab_animals.json items[0]: thiếu "vi"',
      'packs/vocab_animals.json items[0]: thiếu "emoji"',
    ]));
  });

  test('at least four vocabulary words are required', () {
    final pack = readJson(validFiles(), 'packs/vocab_animals.json');
    (pack['items'] as List).removeLast();
    final errors = validateContent(withJson(validFiles(), 'packs/vocab_animals.json', pack));
    expect(errors, contains('Cần ít nhất 4 từ vựng (hiện có 3)'));
  });

  test('vocabulary images are checked against asset paths', () {
    final errors = validateContent(validFiles(), assetPaths: {'images/vocab/cat.png'});
    expect(errors, contains('packs/vocab_animals.json items[1]: không tìm thấy ảnh "images/vocab/dog.png"'));
  });

  group('conversation pack', () {
    const path = 'packs/conversation.json';
    List<String> check(void Function(List items) edit) {
      final pack = readJson(validFiles(), path);
      edit(pack['items'] as List);
      return validateContent(withJson(validFiles(), path, pack));
    }

    test('the pack is required', () {
      final manifest = readJson(validFiles(), 'manifest.json');
      (manifest['packs'] as Map).remove('conversation');
      final files = withJson(validFiles(), 'manifest.json', manifest)..remove(path);
      expect(validateContent(files), contains('manifest.json: thiếu gói "conversation"'));
    });

    test('duplicate ids are reported', () {
      final errors = check((items) => (items[1] as Map)['id'] = 'age');
      expect(errors, contains('$path items[1]: id "age" bị trùng'));
    });

    test('empty question or model is reported', () {
      final errors = check((items) {
        (items[0] as Map)['question'] = '  ';
        (items[0] as Map).remove('model');
      });
      expect(errors, containsAll(['$path items[0]: thiếu "question"', '$path items[0]: thiếu "model"']));
    });

    test('accept needs at least one non-empty group of words', () {
      expect(check((items) => (items[0] as Map)['accept'] = []), contains('$path items[0]: "accept" cần ít nhất một nhóm'));
      expect(check((items) => (items[0] as Map)['accept'] = [[]]),
          contains('$path items[0] accept[0]: nhóm phải là danh sách từ không rỗng'));
      expect(check((items) => (items[0] as Map)['accept'] = [['five', '']]),
          contains('$path items[0] accept[0]: nhóm phải là danh sách từ không rỗng'));
      expect(check((items) => (items[0] as Map).remove('accept')), contains('$path items[0]: "accept" cần ít nhất một nhóm'));
    });

    test('aliases must map a word to a list of words', () {
      expect(check((items) => (items[0] as Map)['aliases'] = {'five': 'fine'}),
          contains('$path items[0] aliases.five: phải là danh sách từ không rỗng'));
      expect(check((items) => (items[0] as Map)['aliases'] = {'five': ['fine', 3]}),
          contains('$path items[0] aliases.five: phải là danh sách từ không rỗng'));
      expect(check((items) => (items[0] as Map)['aliases'] = ['fine']),
          contains('$path items[0]: "aliases" phải là object'));
    });

    test('aliases are optional', () {
      expect(check((items) {}), isEmpty);
    });

    test('image names a vocabulary word, emojiRow is a non-empty string', () {
      expect(check((items) => (items[0] as Map)['image'] = 'lion'), isEmpty);
      expect(check((items) => (items[0] as Map)['emojiRow'] = '⭐⭐⭐'), isEmpty);
      expect(check((items) => (items[0] as Map)['image'] = 'unicorn'),
          contains('$path items[0]: "image" phải là id của một từ vựng (không có "unicorn")'));
      expect(check((items) => (items[0] as Map)['image'] = 3),
          contains('$path items[0]: "image" phải là id của một từ vựng (không có "3")'));
      expect(check((items) => (items[0] as Map)['emojiRow'] = ' '),
          contains('$path items[0]: "emojiRow" phải là chuỗi không rỗng'));
    });

    test('image and emojiRow cannot both be set', () {
      final errors = check((items) {
        (items[0] as Map)['image'] = 'lion';
        (items[0] as Map)['emojiRow'] = '⭐';
      });
      expect(errors, contains('$path items[0]: chỉ dùng một trong "image" hoặc "emojiRow"'));
    });
  });

  group('stories pack', () {
    const path = 'packs/stories.json';
    List<String> check(void Function(List items) edit) {
      final pack = readJson(validFiles(), path);
      edit(pack['items'] as List);
      return validateContent(withJson(validFiles(), path, pack));
    }

    test('the pack is required', () {
      final manifest = readJson(validFiles(), 'manifest.json');
      (manifest['packs'] as Map).remove('stories');
      final files = withJson(validFiles(), 'manifest.json', manifest)..remove(path);
      expect(validateContent(files), contains('manifest.json: thiếu gói "stories"'));
    });

    test('an empty pack is valid', () {
      expect(check((items) => items.clear()), isEmpty);
    });

    test('a bad videoId is reported', () {
      for (final bad in ['short', 'aaaaaaaaaaaa', 'aaaaaaaaaa!', '']) {
        final errors = check((items) => (items[0] as Map)['videoId'] = bad);
        expect(errors, contains('$path items[0]: "videoId" phải gồm 11 ký tự (chữ, số, - hoặc _)'), reason: bad);
      }
      expect(check((items) => (items[0] as Map).remove('videoId')),
          contains('$path items[0]: "videoId" phải gồm 11 ký tự (chữ, số, - hoặc _)'));
    });

    test('id must be yt: plus the videoId', () {
      final errors = check((items) => (items[0] as Map)['id'] = 'yt:zzzzzzzzzzz');
      expect(errors, contains('$path items[0]: id phải là "yt:aaaaaaaaaaa"'));
      expect(check((items) => (items[0] as Map).remove('id')), contains('$path items[0]: id phải là "yt:aaaaaaaaaaa"'));
    });

    test('duplicate ids are reported', () {
      final errors = check((items) => items[1] = {...(items[0] as Map), 'title': 'Khác'});
      expect(errors, contains('$path items[1]: id "yt:aaaaaaaaaaa" bị trùng'));
    });

    test('an empty title is reported', () {
      expect(check((items) => (items[0] as Map)['title'] = '  '), contains('$path items[0]: thiếu "title"'));
      expect(check((items) => (items[0] as Map).remove('title')), contains('$path items[0]: thiếu "title"'));
    });

    test('topic must be one of the four ids', () {
      expect(check((items) => (items[0] as Map)['topic'] = 'cartoons'),
          contains('$path items[0]: topic "cartoons" không hợp lệ'));
      expect(check((items) => (items[0] as Map).remove('topic')), contains('$path items[0]: topic "null" không hợp lệ'));
    });

    test('durationSec must be a positive integer', () {
      for (final bad in [0, -5, 1.5, '600', null]) {
        final errors = check((items) => (items[0] as Map)['durationSec'] = bad);
        expect(errors, contains('$path items[0]: "durationSec" phải là số nguyên dương'), reason: '$bad');
      }
    });

    test('an item must be an object', () {
      expect(check((items) => items[0] = 'x'), contains('$path items[0]: phải là object'));
    });

    test('items must be a list', () {
      final pack = readJson(validFiles(), path)..['items'] = {};
      expect(validateContent(withJson(validFiles(), path, pack)), contains('$path: "items" phải là danh sách'));
    });
  });

  test('multi-part phrases are validated', () {
    final phrases = readJson(validFiles(), 'phrases.json');
    (phrases['items'] as List).add({
      'id': 'two',
      'group': 'g',
      'parts': [
        {'lang': 'en', 'text': 'Hi!'},
        {'lang': 'fr', 'text': ''},
      ],
    });
    final errors = validateContent(withJson(validFiles(), 'phrases.json', phrases));
    expect(errors, containsAll([
      'phrases.json items[${(phrases['items'] as List).length - 1}] parts[1]: "lang" phải là "en" hoặc "vi"',
      'phrases.json items[${(phrases['items'] as List).length - 1}] parts[1]: thiếu "text"',
    ]));
  });

  test('the English version and the Vietnamese help of a phrase are validated', () {
    List<String> check(Map<String, Object> extra) {
      final phrases = readJson(validFiles(), 'phrases.json');
      (phrases['items'] as List).add({'id': 'x', 'group': 'g', 'lang': 'vi', 'text': 'Chào!', ...extra});
      return [
        for (final e in validateContent(withJson(validFiles(), 'phrases.json', phrases))) e.replaceFirst(RegExp(r'items\[\d+\]'), 'x'),
      ];
    }

    expect(check({'en': 'Hello, {name_en}!'}), isEmpty);
    expect(check({'en': ['Find', '{letter}'], 'help': [{'lang': 'vi', 'text': 'Tìm'}]}), isEmpty);
    expect(check({'en': <String>[]}), ['phrases.json x: "en" phải là câu hoặc danh sách câu tiếng Anh']);
    expect(check({'en': 'Hello, Xoài!'}), ['phrases.json x: "en" còn tiếng Việt']);
    expect(check({'en': ['Hi', '{name_vi}!']}), ['phrases.json x: "en" còn tiếng Việt']);
    expect(check({'help': 'Tìm'}), ['phrases.json x: "help" phải là danh sách {"lang", "text"}']);
  });

  test('audio index files must exist and no clip may be orphaned', () {
    const index = '{"clips": {"vi|A": "a.ogg", "vi|B": "b.ogg"}}';
    expect(validateAudioIndex(index, {'audio/a.ogg', 'audio/b.ogg'}), isEmpty);
    expect(validateAudioIndex(index, {'audio/a.ogg'}), contains('audio/index.json: thiếu file "audio/b.ogg"'));
    expect(validateAudioIndex(index, {'audio/a.ogg', 'audio/b.ogg', 'audio/c.ogg'}),
        contains('audio/c.ogg: không có câu nào dùng file này'));
  });

  test('the shipped content/ directory is valid', () {
    final snapshot = readContentDir('content');
    expect(validateContent(snapshot.json, assetPaths: snapshot.assets), isEmpty);
  });

  test('letters need valid strokes', () {
    final letters = readJson(validFiles(), 'packs/letters_en.json');
    (letters['items'] as List)[0] = {
      'char': 'A',
      'example': {'word': 'Apple', 'emoji': '🍎'},
      'strokes': [
        [ {'line': [[0.5, 0.1]]} ],
        [ {'arc': [0.5, 0.5, 0, 0.2, 0, 90]} ],
        [ {'line': [[0.5, 1.5], [0.2, 0.2]]} ],
      ],
    };
    final errors = validateContent(withJson(validFiles(), 'packs/letters_en.json', letters));
    expect(errors, containsAll([
      'packs/letters_en.json items[0] strokes[0][0]: "line" cần ít nhất 2 điểm',
      'packs/letters_en.json items[0] strokes[1][0]: "arc" cần rx, ry > 0 và sweep khác 0',
      'packs/letters_en.json items[0] strokes[2][0]: tọa độ phải trong khoảng 0–1',
    ]));
  });

  test('letters without strokes are reported', () {
    final letters = readJson(validFiles(), 'packs/letters_en.json');
    ((letters['items'] as List)[0] as Map).remove('strokes');
    final errors = validateContent(withJson(validFiles(), 'packs/letters_en.json', letters));
    expect(errors, contains('packs/letters_en.json items[0]: thiếu "strokes"'));
  });

  group('letters_vi', () {
    Map<String, String> withVi(void Function(List items) edit) {
      final letters = readJson(validFiles(), 'packs/letters_vi.json');
      edit(letters['items'] as List);
      return withJson(validFiles(), 'packs/letters_vi.json', letters);
    }

    test('the pack is required', () {
      final manifest = readJson(validFiles(), 'manifest.json');
      (manifest['packs'] as Map).remove('letters_vi');
      final errors = validateContent(withJson(validFiles(), 'manifest.json', manifest));
      expect(errors, contains('manifest.json: thiếu gói "letters_vi"'));
    });

    test('letters need no example, only a spoken name', () {
      expect(validateContent(withVi((_) {})), isEmpty);
    });

    test('a missing or blank spoken name is reported', () {
      final errors = validateContent(withVi((items) {
        (items[0] as Map).remove('spoken');
        (items[1] as Map)['spoken'] = ' ';
      }));
      expect(errors, contains('packs/letters_vi.json items[0]: thiếu "spoken"'));
      expect(errors, contains('packs/letters_vi.json items[1]: thiếu "spoken"'));
    });

    test('a char outside the 29 Vietnamese capitals is reported', () {
      final errors = validateContent(withVi((items) {
        (items[0] as Map)['char'] = 'F'; // Vietnamese has no F
        (items[1] as Map)['char'] = 'ă'; // lowercase
      }));
      expect(errors, contains('packs/letters_vi.json items[0]: "char" phải là một trong 29 chữ in hoa tiếng Việt'));
      expect(errors, contains('packs/letters_vi.json items[1]: "char" phải là một trong 29 chữ in hoa tiếng Việt'));
    });

    test('duplicate letters are reported', () {
      final errors = validateContent(withVi((items) => (items[1] as Map)['char'] = 'A'));
      expect(errors, contains('packs/letters_vi.json items[1]: chữ "A" bị trùng'));
    });

    test('letters need strokes', () {
      final errors = validateContent(withVi((items) => (items[0] as Map).remove('strokes')));
      expect(errors, contains('packs/letters_vi.json items[0]: thiếu "strokes"'));
    });

    test('letters_en still requires an example', () {
      final letters = readJson(validFiles(), 'packs/letters_en.json');
      ((letters['items'] as List)[0] as Map).remove('example');
      final errors = validateContent(withJson(validFiles(), 'packs/letters_en.json', letters));
      expect(errors, contains('packs/letters_en.json items[0]: thiếu "example.word"'));
    });
  });

  group('digits', () {
    Map<String, String> withDigits(void Function(List items) edit) {
      final digits = readJson(validFiles(), 'packs/digits.json');
      edit(digits['items'] as List);
      return withJson(validFiles(), 'packs/digits.json', digits);
    }

    test('the pack is required', () {
      final manifest = readJson(validFiles(), 'manifest.json');
      (manifest['packs'] as Map).remove('digits');
      final errors = validateContent(withJson(validFiles(), 'manifest.json', manifest));
      expect(errors, contains('manifest.json: thiếu gói "digits"'));
    });

    test('ten digits 0-9 in order with strokes are valid', () {
      expect(validateContent(withDigits((_) {})), isEmpty);
    });

    test('fewer or more than ten digits are reported', () {
      expect(
        validateContent(withDigits((items) => items.removeLast())),
        contains('packs/digits.json: cần đúng 10 chữ số "0"–"9" theo thứ tự'),
      );
      expect(
        validateContent(withDigits((items) => items.add({...items.last as Map}))),
        contains('packs/digits.json: cần đúng 10 chữ số "0"–"9" theo thứ tự'),
      );
    });

    test('a digit out of order or not a digit is reported', () {
      final errors = validateContent(withDigits((items) {
        (items[1] as Map)['char'] = '2';
        (items[2] as Map)['char'] = '1';
        (items[3] as Map)['char'] = 'A';
      }));
      expect(errors, contains('packs/digits.json items[1]: "char" phải là "1"'));
      expect(errors, contains('packs/digits.json items[2]: "char" phải là "2"'));
      expect(errors, contains('packs/digits.json items[3]: "char" phải là "3"'));
    });

    test('digits need valid strokes', () {
      final errors = validateContent(withDigits((items) {
        (items[0] as Map).remove('strokes');
        (items[1] as Map)['strokes'] = [
          [ {'line': [[0.5, 1.5], [0.2, 0.2]]} ],
        ];
      }));
      expect(errors, contains('packs/digits.json items[0]: thiếu "strokes"'));
      expect(errors, contains('packs/digits.json items[1] strokes[0][0]: tọa độ phải trong khoảng 0–1'));
    });

    test('items must be objects', () {
      final errors = validateContent(withDigits((items) => items[4] = 'four'));
      expect(errors, contains('packs/digits.json items[4]: phải là object'));
    });
  });

  group('tones', () {
    Map<String, String> withTones(void Function(List items) edit) {
      final tones = readJson(validFiles(), 'packs/tones.json');
      edit(tones['items'] as List);
      return withJson(validFiles(), 'packs/tones.json', tones);
    }

    test('the pack is required', () {
      final manifest = readJson(validFiles(), 'manifest.json');
      (manifest['packs'] as Map).remove('tones');
      final errors = validateContent(withJson(validFiles(), 'manifest.json', manifest));
      expect(errors, contains('manifest.json: thiếu gói "tones"'));
    });

    test('the five tones sac, huyen, hoi, nga, nang in order with name, mark and strokes are valid', () {
      expect(validateContent(withTones((_) {})), isEmpty);
      expect(toneIds, ['sac', 'huyen', 'hoi', 'nga', 'nang']);
    });

    test('fewer or more than five tones are reported', () {
      const error = 'packs/tones.json: cần đúng 5 dấu sac, huyen, hoi, nga, nang theo thứ tự';
      expect(validateContent(withTones((items) => items.removeLast())), contains(error));
      expect(validateContent(withTones((items) => items.add({...items.last as Map}))), contains(error));
    });

    test('a tone out of order is reported', () {
      final errors = validateContent(withTones((items) {
        (items[0] as Map)['id'] = 'huyen';
        (items[1] as Map)['id'] = 'sac';
      }));
      expect(errors, contains('packs/tones.json items[0]: "id" phải là "sac"'));
      expect(errors, contains('packs/tones.json items[1]: "id" phải là "huyen"'));
    });

    test('a tone needs a name, a mark and valid strokes', () {
      final errors = validateContent(withTones((items) {
        (items[0] as Map).remove('name');
        (items[1] as Map)['mark'] = ' ';
        (items[2] as Map).remove('strokes');
        (items[3] as Map)['strokes'] = [
          [ {'arc': [0.5, 0.5, 0, 0.1, 0, 360]} ],
        ];
      }));
      expect(errors, contains('packs/tones.json items[0]: thiếu "name"'));
      expect(errors, contains('packs/tones.json items[1]: thiếu "mark"'));
      expect(errors, contains('packs/tones.json items[2]: thiếu "strokes"'));
      expect(errors, contains('packs/tones.json items[3] strokes[0][0]: "arc" cần rx, ry > 0 và sweep khác 0'));
    });

    test('items must be objects', () {
      final errors = validateContent(withTones((items) => items[4] = 'nang'));
      expect(errors, contains('packs/tones.json items[4]: phải là object'));
    });
  });

  group('coloring pack', () {
    Map<String, String> withPages(void Function(List items) edit) {
      final pack = readJson(validFiles(), 'packs/coloring.json');
      edit(pack['items'] as List);
      return withJson(validFiles(), 'packs/coloring.json', pack);
    }

    List regions(List items, [int page = 0]) => (items[page] as Map)['regions'] as List;

    test('the pack is required', () {
      final manifest = readJson(validFiles(), 'manifest.json');
      (manifest['packs'] as Map).remove('coloring');
      final errors = validateContent(withJson(validFiles(), 'manifest.json', manifest));
      expect(errors, contains('manifest.json: thiếu gói "coloring"'));
    });

    test('an empty pack is reported', () {
      expect(validateContent(withPages((items) => items.clear())), contains('packs/coloring.json: "items" phải là danh sách không rỗng'));
    });

    test('pages need a unique id, vi and en names and at least 5 regions', () {
      final errors = validateContent(withPages((items) {
        items.add({...items[0] as Map});
        items.add({...items[0] as Map, 'id': 'tree', 'en': ' '});
        items.add({...items[0] as Map, 'id': 'cat', 'regions': regions(items).take(4).toList()});
        items.add('nope');
        (items[0] as Map).remove('vi');
      }));
      expect(errors, contains('packs/coloring.json items[0]: thiếu "vi"'));
      expect(errors, contains('packs/coloring.json items[1]: id "snowman" bị trùng'));
      expect(errors, contains('packs/coloring.json items[2]: thiếu "en"'));
      expect(errors, contains('packs/coloring.json items[3]: cần ít nhất 5 vùng'));
      expect(errors, contains('packs/coloring.json items[4]: phải là object'));
    });

    test('regions need a unique id, unique names and shapes', () {
      final errors = validateContent(withPages((items) {
        final r = regions(items);
        r.add({...r[0] as Map});
        r.add({...r[1] as Map, 'id': 'head2'});
        r.add({'id': 'x', 'vi': 'x', 'en': 'X', 'shapes': []});
        r.add({'id': 'y', 'vi': 'y', 'shapes': [{'ellipse': [0.5, 0.5, 0.1, 0.1]}]});
      }));
      const w = 'packs/coloring.json items[0]';
      expect(errors, contains('$w regions[6]: id "body" bị trùng'));
      expect(errors, contains('$w regions[7]: tên "cái đầu" bị trùng'));
      expect(errors, contains('$w regions[8]: thiếu "shapes"'));
      expect(errors, contains('$w regions[9]: thiếu "en"'));
    });

    test('shapes must be a valid poly, ellipse or rect inside the unit box', () {
      final errors = validateContent(withPages((items) {
        final r = regions(items);
        (r[0] as Map)['shapes'] = [
          {'poly': [[0.1, 0.1], [0.2, 0.2]]},
          {'poly': [[0.1, 0.1], [1.2, 0.2], [0.3, 0.4]]},
          {'ellipse': [0.5, 0.5, 0, 0.1]},
          {'ellipse': [0.95, 0.5, 0.1, 0.1]},
          {'rect': [0.1, 0.1, 0.5]},
          {'rect': [0.6, 0.6, 0.5, 0.2]},
          {'circle': [0.5, 0.5, 0.1]},
        ];
      }));
      const w = 'packs/coloring.json items[0] regions[0] shapes';
      expect(errors, contains('$w[0]: "poly" cần ít nhất 3 điểm'));
      expect(errors, contains('$w[1]: tọa độ phải trong khoảng 0–1'));
      expect(errors, contains('$w[2]: "ellipse" cần [cx, cy, rx, ry] với rx, ry > 0'));
      expect(errors, contains('$w[3]: hình phải nằm trong khung 0–1'));
      expect(errors, contains('$w[4]: "rect" cần [x, y, w, h] hoặc [x, y, w, h, r] với w, h > 0'));
      expect(errors, contains('$w[5]: hình phải nằm trong khung 0–1'));
      expect(errors, contains('$w[6]: cần "poly", "ellipse" hoặc "rect"'));
    });

    test('detail lines use the stroke format', () {
      final errors = validateContent(withPages((items) {
        (items[0] as Map)['lines'] = [
          [ {'line': [[0.1, 0.1], [1.5, 0.1]]} ],
        ];
      }));
      expect(errors, contains('packs/coloring.json items[0] lines[0][0]: tọa độ phải trong khoảng 0–1'));
    });
  });
}

const _vocabImages = {
  'images/vocab/cat.png',
  'images/vocab/dog.png',
  'images/vocab/lion.png',
  'images/vocab/duck.png',
};
