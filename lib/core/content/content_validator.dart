import 'dart:convert';

const requiredPacks = ['letters_en', 'letters_vi', 'digits', 'tones', 'conversation', 'stories', 'coloring'];

/// The five Vietnamese tone marks of packs/tones.json, in teaching order.
const toneIds = ['sac', 'huyen', 'hoi', 'nga', 'nang'];

/// The 29 Vietnamese capitals, in teaching order.
const viLetters = ['A', 'Ă', 'Â', 'B', 'C', 'D', 'Đ', 'E', 'Ê', 'G', 'H', 'I', 'K', 'L', 'M', 'N', 'O', 'Ô', 'Ơ', 'P', 'Q', 'R', 'S', 'T', 'U', 'Ư', 'V', 'X', 'Y'];

const requiredFiles = ['phrases', 'castle', 'characters', 'profile_defaults'];

/// Phrase ids the app code refers to directly.
const requiredPhraseIds = {
  'greet_vi',
  'greet_en',
  'vi_try_again',
  'letter_example',
  'trace_prompt',
  'game_balloon',
  'balloon_prompt',
  'balloon_correct',
  'balloon_wrong_this',
  'balloon_wrong_find',
  'game_trace',
  'game_trace_letters',
  'game_trace_numbers',
  'trace_num_prompt',
  'trace_num_done',
  'trace_num_unlock',
  'game_talk',
  'talk_question',
  'talk_again',
  'talk_say_after',
  'talk_hold_hint',
  'talk_move_on',
  'game_vi',
  'game_vocab',
  'vocab_prompt',
  'vocab_correct',
  'vocab_hint',
  'game_castle',
  'go_home',
  'coming_soon',
  'round_done',
  'quest_done',
  'gift_open',
  'castle_level_up',
  'friend_unlocked',
  'error_home',
  'snowflake_count',
  'snowflake_many',
  'vi_balloon_prompt',
  'vi_balloon_correct',
  'vi_balloon_wrong_this',
  'vi_balloon_wrong_find',
  'vi_trace_prompt',
  'vi_trace_done',
  'game_vi_balloon',
  'game_vi_trace',
  'game_vi_tone',
  'vi_tone_prompt',
  'vi_tone_done',
  'game_compare',
  'compare_more',
  'compare_fewer',
  'compare_ask',
  'compare_right_more',
  'compare_right_fewer',
  'compare_right_gt',
  'compare_right_lt',
  'compare_right_eq',
  'compare_try_again',
  'compare_level_up',
  'game_memory',
  'memory_prompt',
  'memory_prompt_words',
  'memory_word',
  'memory_match',
  'memory_level_up',
  'game_story',
  'story_pick',
  'story_error',
  'story_bye',
  'story_offline',
  'game_coloring',
  'coloring_pick',
  'coloring_mode_free',
  'coloring_mode_guided',
  'coloring_color',
  'coloring_ask',
  'coloring_right',
  'coloring_wrong_region',
  'coloring_wrong_color',
  'coloring_pick_color',
  'coloring_saved',
  'game_gallery',
  'gallery_empty',
};

/// Phrase groups the app picks from at random.
const requiredPhraseGroups = {'try_again'};

/// Paths (relative to content/) referenced by a manifest.
List<String> manifestPaths(Map<String, dynamic> manifest) => [
      for (final name in (manifest['packs'] as Map<String, dynamic>).keys) 'packs/$name.json',
      for (final name in (manifest['files'] as Map<String, dynamic>).keys) '$name.json',
    ];

/// Validates content files. [files] maps paths relative to content/ to JSON
/// text. When [assetPaths] is given, image references must exist in it.
/// Returns human-readable errors; an empty list means the content is valid.
List<String> validateContent(Map<String, String> files, {Set<String>? assetPaths}) {
  final errors = <String>[];
  final manifest = _decode(files, 'manifest.json', errors);
  if (manifest == null) return errors;
  final packs = manifest['packs'];
  final others = manifest['files'];
  if (packs is! Map<String, dynamic> || others is! Map<String, dynamic>) {
    return [...errors, 'manifest.json: thiếu "packs" hoặc "files"'];
  }
  for (final name in requiredPacks) {
    if (!packs.containsKey(name)) errors.add('manifest.json: thiếu gói "$name"');
  }
  for (final name in requiredFiles) {
    if (!others.containsKey(name)) errors.add('manifest.json: thiếu file "$name"');
  }
  final declared = <String, Object?>{
    for (final e in packs.entries) 'packs/${e.key}.json': e.value,
    for (final e in others.entries) '${e.key}.json': e.value,
  };
  final docs = <String, Map<String, dynamic>>{};
  for (final entry in declared.entries) {
    final json = _decode(files, entry.key, errors);
    if (json == null) continue;
    docs[entry.key] = json;
    final version = entry.value;
    if (version is! int || version < 1) {
      errors.add('manifest.json: version của ${entry.key} phải là số nguyên dương');
    } else if (json['version'] != version) {
      errors.add('${entry.key}: version ${json['version']} khác với manifest ($version)');
    }
  }
  if (errors.isNotEmpty) return errors;

  void checkImage(String where, Object? image) {
    if (image == null || assetPaths == null) return;
    if (image is! String || !assetPaths.contains(image)) {
      errors.add('$where: không tìm thấy ảnh "$image"');
    }
  }

  _checkLetters('letters_en', docs['packs/letters_en.json']!, errors, checkImage);
  _checkLetters('letters_vi', docs['packs/letters_vi.json']!, errors, checkImage);
  _checkDigits(docs['packs/digits.json']!, errors);
  _checkTones(docs['packs/tones.json']!, errors);
  final vocabIds = {
    for (final name in packs.keys.where((n) => n.startsWith('vocab_')))
      if (docs['packs/$name.json']?['items'] case final List items)
        for (final item in items)
          if (item case {'id': final String id}) id,
  };
  _checkConversation(docs['packs/conversation.json']!, vocabIds, errors);
  _checkStories(docs['packs/stories.json']!, errors);
  _checkColoring(docs['packs/coloring.json']!, errors);
  _checkVocab(packs.keys, docs, errors, checkImage);
  _checkPhrases(docs['phrases.json']!, errors);
  final friends = _checkCastle(docs['castle.json']!, errors);
  _checkCharacters(docs['characters.json']!, friends, errors, checkImage);
  _checkProfile(docs['profile_defaults.json']!, errors);
  return errors;
}

Map<String, dynamic>? _decode(Map<String, String> files, String path, List<String> errors) {
  final text = files[path];
  if (text == null) {
    errors.add('$path: thiếu file');
    return null;
  }
  try {
    final json = jsonDecode(text);
    if (json is Map<String, dynamic>) return json;
    errors.add('$path: phải là một object JSON');
  } on FormatException catch (e) {
    errors.add('$path: JSON lỗi — ${e.message}');
  }
  return null;
}

bool _nonEmpty(Object? v) => v is String && v.trim().isNotEmpty;

void _checkLetters(
  String pack,
  Map<String, dynamic> doc,
  List<String> errors,
  void Function(String where, Object? image) checkImage,
) {
  final items = doc['items'];
  if (items is! List || items.isEmpty) {
    errors.add('packs/$pack.json: "items" phải là danh sách không rỗng');
    return;
  }
  final vi = pack == 'letters_vi';
  final seen = <String>{};
  for (final (i, item) in items.indexed) {
    final where = 'packs/$pack.json items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    final char = item['char'];
    final validChar = char is String && (vi ? viLetters.contains(char) : RegExp(r'^[A-Z]$').hasMatch(char));
    if (!validChar) {
      errors.add(vi
          ? '$where: "char" phải là một trong 29 chữ in hoa tiếng Việt'
          : '$where: "char" phải là một chữ in hoa A–Z');
    } else if (!seen.add(char)) {
      errors.add('$where: chữ "$char" bị trùng');
    }
    _checkStrokes(item['strokes'], where, errors);
    if (vi) {
      if (!_nonEmpty(item['spoken'])) errors.add('$where: thiếu "spoken"');
      continue;
    }
    final example = item['example'];
    if (example is! Map<String, dynamic> || !_nonEmpty(example['word'])) {
      errors.add('$where: thiếu "example.word"');
      continue;
    }
    if (!_nonEmpty(example['emoji']) && !_nonEmpty(example['image'])) {
      errors.add('$where: cần "example.emoji" hoặc "example.image"');
    }
    checkImage(where, example['image']);
  }
}

/// digits.json: exactly the ten digits "0"–"9", in order, each with strokes.
void _checkDigits(Map<String, dynamic> doc, List<String> errors) {
  const where = 'packs/digits.json';
  final items = doc['items'];
  if (items is! List || items.length != 10) {
    errors.add('$where: cần đúng 10 chữ số "0"–"9" theo thứ tự');
    if (items is! List) return;
  }
  for (final (i, item) in items.indexed) {
    final w = '$where items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$w: phải là object');
      continue;
    }
    if (i < 10 && item['char'] != '$i') errors.add('$w: "char" phải là "$i"');
    _checkStrokes(item['strokes'], w, errors);
  }
}

/// tones.json: exactly the five tones of [toneIds], in order, each with a name, a mark and strokes.
void _checkTones(Map<String, dynamic> doc, List<String> errors) {
  const where = 'packs/tones.json';
  final items = doc['items'];
  if (items is! List || items.length != toneIds.length) {
    errors.add('$where: cần đúng ${toneIds.length} dấu ${toneIds.join(', ')} theo thứ tự');
    if (items is! List) return;
  }
  for (final (i, item) in items.indexed) {
    final w = '$where items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$w: phải là object');
      continue;
    }
    if (i < toneIds.length && item['id'] != toneIds[i]) errors.add('$w: "id" phải là "${toneIds[i]}"');
    for (final field in ['name', 'mark']) {
      if (!_nonEmpty(item[field])) errors.add('$w: thiếu "$field"');
    }
    _checkStrokes(item['strokes'], w, errors);
  }
}

/// [field] names the list in messages: `strokes`, or a coloring page's detail `lines`.
void _checkStrokes(Object? strokes, String where, List<String> errors, {String field = 'strokes'}) {
  if (strokes is! List || strokes.isEmpty) {
    errors.add('$where: thiếu "$field"');
    return;
  }
  bool inBox(Object? v) => v is num && v >= 0 && v <= 1;
  for (final (si, stroke) in strokes.indexed) {
    if (stroke is! List || stroke.isEmpty) {
      errors.add('$where $field[$si]: nét phải là danh sách đoạn không rỗng');
      continue;
    }
    for (final (gi, seg) in stroke.indexed) {
      final sw = '$where $field[$si][$gi]';
      if (seg is! Map<String, dynamic>) {
        errors.add('$sw: phải là object');
        continue;
      }
      final line = seg['line'];
      final arc = seg['arc'];
      if (line is List) {
        if (line.length < 2) {
          errors.add('$sw: "line" cần ít nhất 2 điểm');
        } else if (!line.every((p) => p is List && p.length == 2 && inBox(p[0]) && inBox(p[1]))) {
          errors.add('$sw: tọa độ phải trong khoảng 0–1');
        }
      } else if (arc is List) {
        if (arc.length != 6 || !arc.every((v) => v is num)) {
          errors.add('$sw: "arc" cần 6 số [cx, cy, rx, ry, start, sweep]');
        } else if ((arc[2] as num) <= 0 || (arc[3] as num) <= 0 || arc[5] == 0) {
          errors.add('$sw: "arc" cần rx, ry > 0 và sweep khác 0');
        } else if (!inBox(arc[0]) || !inBox(arc[1])) {
          errors.add('$sw: tọa độ phải trong khoảng 0–1');
        }
      } else {
        errors.add('$sw: cần "line" hoặc "arc"');
      }
    }
  }
}

void _checkVocab(
  Iterable<String> packNames,
  Map<String, Map<String, dynamic>> docs,
  List<String> errors,
  void Function(String where, Object? image) checkImage,
) {
  final names = packNames.where((n) => n.startsWith('vocab_')).toList();
  if (names.isEmpty) {
    errors.add('manifest.json: cần ít nhất một gói từ vựng "vocab_..."');
    return;
  }
  final seen = <String, String>{};
  var total = 0;
  for (final name in names) {
    final path = 'packs/$name.json';
    final items = docs[path]?['items'];
    if (items is! List || items.isEmpty) {
      errors.add('$path: "items" phải là danh sách không rỗng');
      continue;
    }
    for (final (i, item) in items.indexed) {
      final where = '$path items[$i]';
      if (item is! Map<String, dynamic>) {
        errors.add('$where: phải là object');
        continue;
      }
      total++;
      final id = item['id'];
      if (!_nonEmpty(id)) {
        errors.add('$where: thiếu "id"');
      } else if (seen.containsKey(id)) {
        errors.add(seen[id] == path ? '$where: id "$id" bị trùng' : '$where: id "$id" đã có ở gói khác');
      } else {
        seen[id as String] = path;
      }
      for (final field in ['word', 'vi', 'emoji']) {
        if (!_nonEmpty(item[field])) errors.add('$where: thiếu "$field"');
      }
      checkImage(where, item['image']);
    }
  }
  if (total < 4) errors.add('Cần ít nhất 4 từ vựng (hiện có $total)');
}

/// [vocabIds]: the vocabulary words an item's `image` may name.
void _checkConversation(Map<String, dynamic> doc, Set<String> vocabIds, List<String> errors) {
  const path = 'packs/conversation.json';
  final items = doc['items'];
  if (items is! List || items.isEmpty) {
    errors.add('$path: "items" phải là danh sách không rỗng');
    return;
  }
  final seen = <String>{};
  for (final (i, item) in items.indexed) {
    final where = '$path items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    final id = item['id'];
    if (!_nonEmpty(id)) {
      errors.add('$where: thiếu "id"');
    } else if (!seen.add(id as String)) {
      errors.add('$where: id "$id" bị trùng');
    }
    for (final field in ['question', 'question_vi', 'model']) {
      if (!_nonEmpty(item[field])) errors.add('$where: thiếu "$field"');
    }
    final image = item['image'];
    final emojiRow = item['emojiRow'];
    if (image != null && emojiRow != null) {
      errors.add('$where: chỉ dùng một trong "image" hoặc "emojiRow"');
    }
    if (image != null && !(image is String && vocabIds.contains(image))) {
      errors.add('$where: "image" phải là id của một từ vựng (không có "$image")');
    }
    if (emojiRow != null && !_nonEmpty(emojiRow)) errors.add('$where: "emojiRow" phải là chuỗi không rỗng');
    final accept = item['accept'];
    if (accept is! List || accept.isEmpty) {
      errors.add('$where: "accept" cần ít nhất một nhóm');
    } else {
      for (final (g, group) in accept.indexed) {
        if (group is! List || group.isEmpty || !group.every(_nonEmpty)) {
          errors.add('$where accept[$g]: nhóm phải là danh sách từ không rỗng');
        }
      }
    }
    final aliases = item['aliases'];
    if (aliases == null) continue;
    if (aliases is! Map<String, dynamic>) {
      errors.add('$where: "aliases" phải là object');
      continue;
    }
    for (final e in aliases.entries) {
      final list = e.value;
      if (list is! List || list.isEmpty || !list.every(_nonEmpty)) {
        errors.add('$where aliases.${e.key}: phải là danh sách từ không rỗng');
      }
    }
  }
}

final _videoIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');
const _storyTopicIds = {'fairy_vi', 'princess', 'english', 'labrador', 'fairy_world', 'other'};

/// The stories pack may be empty, but every item it has must be playable.
void _checkStories(Map<String, dynamic> doc, List<String> errors) {
  const path = 'packs/stories.json';
  final items = doc['items'];
  if (items is! List) {
    errors.add('$path: "items" phải là danh sách');
    return;
  }
  final seen = <String>{};
  for (final (i, item) in items.indexed) {
    final where = '$path items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    final videoId = item['videoId'];
    final validVideoId = videoId is String && _videoIdPattern.hasMatch(videoId);
    if (!validVideoId) errors.add('$where: "videoId" phải gồm 11 ký tự (chữ, số, - hoặc _)');
    final id = item['id'];
    if (validVideoId && id != 'yt:$videoId') errors.add('$where: id phải là "yt:$videoId"');
    if (id is String && !seen.add(id)) errors.add('$where: id "$id" bị trùng');
    if (!_nonEmpty(item['title'])) errors.add('$where: thiếu "title"');
    if (!_storyTopicIds.contains(item['topic'])) errors.add('$where: topic "${item['topic']}" không hợp lệ');
    final duration = item['durationSec'];
    if (duration is! int || duration <= 0) errors.add('$where: "durationSec" phải là số nguyên dương');
  }
}

/// Fewest regions a coloring page may have: Elsa asks for 5 different ones per round.
const minColoringRegions = 5;

/// coloring.json: pictures made of fillable regions, each a list of shapes in the unit box.
void _checkColoring(Map<String, dynamic> doc, List<String> errors) {
  const path = 'packs/coloring.json';
  final items = doc['items'];
  if (items is! List || items.isEmpty) {
    errors.add('$path: "items" phải là danh sách không rỗng');
    return;
  }
  final pageIds = <String>{};
  for (final (i, page) in items.indexed) {
    final where = '$path items[$i]';
    if (page is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    final id = page['id'];
    if (!_nonEmpty(id)) {
      errors.add('$where: thiếu "id"');
    } else if (!pageIds.add(id as String)) {
      errors.add('$where: id "$id" bị trùng');
    }
    for (final field in ['vi', 'en']) {
      if (!_nonEmpty(page[field])) errors.add('$where: thiếu "$field"');
    }
    final regions = page['regions'];
    if (regions is! List || regions.length < minColoringRegions) {
      errors.add('$where: cần ít nhất $minColoringRegions vùng');
    }
    if (regions is List) {
      final ids = <String>{};
      final names = <String>{};
      for (final (j, region) in regions.indexed) {
        final rw = '$where regions[$j]';
        if (region is! Map<String, dynamic>) {
          errors.add('$rw: phải là object');
          continue;
        }
        final rid = region['id'];
        if (!_nonEmpty(rid)) {
          errors.add('$rw: thiếu "id"');
        } else if (!ids.add(rid as String)) {
          errors.add('$rw: id "$rid" bị trùng');
        }
        for (final field in ['vi', 'en']) {
          if (!_nonEmpty(region[field])) errors.add('$rw: thiếu "$field"');
        }
        // Elsa's request names the region in Vietnamese, so two regions can't share a name.
        final vi = region['vi'];
        if (_nonEmpty(vi) && !names.add(vi as String)) errors.add('$rw: tên "$vi" bị trùng');
        final shapes = region['shapes'];
        if (shapes is! List || shapes.isEmpty) {
          errors.add('$rw: thiếu "shapes"');
          continue;
        }
        for (final (k, shape) in shapes.indexed) {
          _checkShape(shape, '$rw shapes[$k]', errors);
        }
      }
    }
    // Detail lines are optional.
    final lines = page['lines'];
    if (lines != null && !(lines is List && lines.isEmpty)) _checkStrokes(lines, where, errors, field: 'lines');
  }
}

void _checkShape(Object? shape, String where, List<String> errors) {
  bool inBox(Object? v) => v is num && v >= 0 && v <= 1;
  // Sums like 0.8 + 0.2 may land a hair past 1.
  bool near(num v) => v >= -1e-9 && v <= 1 + 1e-9;
  bool nums(Object? v, Set<int> lengths) => v is List && lengths.contains(v.length) && v.every((n) => n is num);
  const outside = 'hình phải nằm trong khung 0–1';
  if (shape is! Map<String, dynamic>) {
    errors.add('$where: phải là object');
    return;
  }
  final poly = shape['poly'];
  final ellipse = shape['ellipse'];
  final rect = shape['rect'];
  if (poly != null) {
    if (poly is! List || poly.length < 3) {
      errors.add('$where: "poly" cần ít nhất 3 điểm');
    } else if (!poly.every((p) => p is List && p.length == 2 && inBox(p[0]) && inBox(p[1]))) {
      errors.add('$where: tọa độ phải trong khoảng 0–1');
    }
  } else if (ellipse != null) {
    if (!nums(ellipse, {4}) || ((ellipse as List)[2] as num) <= 0 || (ellipse[3] as num) <= 0) {
      errors.add('$where: "ellipse" cần [cx, cy, rx, ry] với rx, ry > 0');
    } else {
      final [cx as num, cy as num, rx as num, ry as num] = ellipse;
      if (![cx - rx, cx + rx, cy - ry, cy + ry].every(near)) errors.add('$where: $outside');
    }
  } else if (rect != null) {
    if (!nums(rect, {4, 5}) || ((rect as List)[2] as num) <= 0 || (rect[3] as num) <= 0) {
      errors.add('$where: "rect" cần [x, y, w, h] hoặc [x, y, w, h, r] với w, h > 0');
    } else {
      final [x as num, y as num, w as num, h as num, ...] = rect;
      if (![x, y, x + w, y + h].every(near)) errors.add('$where: $outside');
    }
  } else {
    errors.add('$where: cần "poly", "ellipse" hoặc "rect"');
  }
}

void _checkPhrases(Map<String, dynamic> doc, List<String> errors) {
  final items = doc['items'];
  if (items is! List || items.isEmpty) {
    errors.add('phrases.json: "items" phải là danh sách không rỗng');
    return;
  }
  final ids = <String>{};
  final groups = <String>{};
  for (final (i, item) in items.indexed) {
    final where = 'phrases.json items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    final id = item['id'];
    if (!_nonEmpty(id)) {
      errors.add('$where: thiếu "id"');
    } else if (!ids.add(id as String)) {
      errors.add('$where: id "$id" bị trùng');
    }
    final parts = item['parts'];
    if (parts != null) {
      if (parts is! List || parts.isEmpty) {
        errors.add('$where: "parts" phải là danh sách không rỗng');
      } else {
        for (final (j, part) in parts.indexed) {
          final pw = '$where parts[$j]';
          if (part is! Map<String, dynamic>) {
            errors.add('$pw: phải là object');
            continue;
          }
          if (part['lang'] != 'en' && part['lang'] != 'vi') errors.add('$pw: "lang" phải là "en" hoặc "vi"');
          if (!_nonEmpty(part['text'])) errors.add('$pw: thiếu "text"');
        }
      }
    } else {
      if (item['lang'] != 'en' && item['lang'] != 'vi') errors.add('$where: "lang" phải là "en" hoặc "vi"');
      if (!_nonEmpty(item['text'])) errors.add('$where: thiếu "text"');
    }
    _checkEnglish(item, where, errors);
    final group = item['group'];
    if (!_nonEmpty(group)) {
      errors.add('$where: thiếu "group"');
    } else {
      groups.add(group as String);
    }
  }
  for (final id in requiredPhraseIds) {
    if (!ids.contains(id)) errors.add('phrases.json: thiếu câu bắt buộc "$id"');
  }
  for (final group in requiredPhraseGroups) {
    if (!groups.contains(group)) errors.add('phrases.json: thiếu nhóm câu "$group"');
  }
}

/// The optional English version ("en": a text or a list of texts) and Vietnamese meaning
/// ("help": parts) of a phrase.
void _checkEnglish(Map<String, dynamic> item, String where, List<String> errors) {
  final en = item['en'];
  if (en != null) {
    final texts = en is List ? en : [en];
    if (texts.isEmpty || !texts.every(_nonEmpty)) {
      errors.add('$where: "en" phải là câu hoặc danh sách câu tiếng Anh');
    } else if (texts.any((t) => _vietnamese.hasMatch(t as String) || t.contains('_vi}') || t.contains('{Vi}'))) {
      errors.add('$where: "en" còn tiếng Việt');
    }
  }
  final help = item['help'];
  if (help != null) {
    final ok = help is List &&
        help.isNotEmpty &&
        help.every((p) => p is Map<String, dynamic> && (p['lang'] == 'en' || p['lang'] == 'vi') && _nonEmpty(p['text']));
    if (!ok) errors.add('$where: "help" phải là danh sách {"lang", "text"}');
  }
}

final _vietnamese = RegExp('[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ]', caseSensitive: false);

Set<String> _checkCastle(Map<String, dynamic> doc, List<String> errors) {
  final friends = <String>{};
  final items = doc['items'];
  if (items is! List || items.isEmpty) {
    errors.add('castle.json: "items" phải là danh sách không rỗng');
    return friends;
  }
  var previous = -1;
  for (final (i, item) in items.indexed) {
    final where = 'castle.json items[$i]';
    if (item is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    if (item['level'] != i + 1) errors.add('$where: "level" phải là ${i + 1}');
    final flakes = item['snowflakes'];
    if (flakes is! int) {
      errors.add('$where: "snowflakes" phải là số nguyên');
      continue;
    }
    if (i == 0 && flakes != 0) errors.add('$where: mốc đầu tiên phải là 0 bông tuyết');
    if (i > 0 && flakes <= previous) errors.add('$where: "snowflakes" phải tăng dần');
    previous = flakes;
    final friend = item['friend'];
    if (friend == null) continue;
    if (_nonEmpty(friend)) {
      friends.add(friend as String);
    } else {
      errors.add('$where: "friend" không hợp lệ');
    }
  }
  return friends;
}

void _checkCharacters(
  Map<String, dynamic> doc,
  Set<String> friends,
  List<String> errors,
  void Function(String where, Object? image) checkImage,
) {
  final items = doc['items'];
  if (items is! Map<String, dynamic>) {
    errors.add('characters.json: "items" phải là object');
    return;
  }
  for (final id in {'elsa', ...friends}) {
    if (!items.containsKey(id)) errors.add('characters.json: thiếu nhân vật "$id"');
  }
  for (final entry in items.entries) {
    final where = 'characters.json ${entry.key}';
    final c = entry.value;
    if (c is! Map<String, dynamic>) {
      errors.add('$where: phải là object');
      continue;
    }
    if (!_nonEmpty(c['name'])) errors.add('$where: thiếu "name"');
    if (!_nonEmpty(c['emoji'])) errors.add('$where: thiếu "emoji"');
    checkImage(where, c['image']);
  }
}

void _checkProfile(Map<String, dynamic> doc, List<String> errors) {
  if (!_nonEmpty(doc['name_en'])) errors.add('profile_defaults.json: thiếu "name_en"');
  if (!_nonEmpty(doc['name_vi'])) errors.add('profile_defaults.json: thiếu "name_vi"');
  final limit = doc['daily_limit_min'];
  if (limit is! int || limit < 0) {
    errors.add('profile_defaults.json: "daily_limit_min" phải là số nguyên ≥ 0');
  }
}

/// Checks content/audio/index.json against the files present (paths relative to content/).
List<String> validateAudioIndex(String indexJson, Set<String> assetPaths) {
  final errors = <String>[];
  final Map<String, dynamic> clips;
  try {
    clips = (jsonDecode(indexJson) as Map<String, dynamic>)['clips'] as Map<String, dynamic>;
  } on Object catch (e) {
    return ['audio/index.json: không đọc được ($e)'];
  }
  final used = <String>{};
  for (final file in clips.values) {
    final path = 'audio/$file';
    used.add(path);
    if (!assetPaths.contains(path)) errors.add('audio/index.json: thiếu file "$path"');
  }
  for (final path in assetPaths.where((p) => p.startsWith('audio/') && p.endsWith('.ogg'))) {
    if (!used.contains(path)) errors.add('$path: không có câu nào dùng file này');
  }
  return errors;
}
