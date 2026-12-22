import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../app/theme.dart';
import '../core/voice/utterances.dart';

/// The child's snowflake total. Tapping it makes Elsa say the number (up to [maxSpokenCount]).
class SnowflakeCounter extends ConsumerWidget {
  const SnowflakeCounter({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final voice = ref.read(voiceProvider);
        // Bigger totals have no recorded number.
        if (count > maxSpokenCount) {
          voice.say('snowflake_many');
        } else {
          voice.say('snowflake_count', vars: {'count': '$count'});
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: NoelColors.shadow.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Text(
          '❄️ $count',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: NoelColors.deepRed),
        ),
      ),
    );
  }
}
