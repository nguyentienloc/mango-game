import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/shared/snowflake_counter.dart';

import '../support/fakes.dart';
import '../support/test_app.dart';

void main() {
  late ContentBundle content;
  setUpAll(() async => content = await ContentRepository(FileContentSource('content')).load());

  for (final (count, said) in [
    (999, ['Xoài đã kiếm được', '999', 'bông tuyết rồi, giỏi quá nè!']),
    (1000, ['Xoài có nhiều bông tuyết lắm rồi, giỏi quá nè!']),
  ]) {
    testWidgets('tapping a total of $count only says recorded lines', (tester) async {
      final tts = FakeTts();
      await tester.pumpWidget(testApp(content: content, tts: tts, home: SnowflakeCounter(count: count)));
      await tester.tap(find.byType(SnowflakeCounter));
      await tester.pump(const Duration(seconds: 1));
      expect(tts.texts, said);
    });
  }
}
