import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/reward_controller.dart';
import '../../app/theme.dart';
import '../../core/rewards/reward_state.dart';
import '../../shared/big_button.dart';
import '../../shared/castle_view.dart';
import '../../shared/character_view.dart';
import '../../shared/noel_background.dart';
import '../../shared/snowflake_counter.dart';
import 'gallery_screen.dart';

class CastleScreen extends ConsumerWidget {
  const CastleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(rewardStateProvider).value ?? const RewardState();
    final levels = ref.watch(contentProvider).castle;
    final current = levels.firstWhere((l) => l.level == rewards.castleLevel);
    final next = levels.where((l) => l.level == rewards.castleLevel + 1).firstOrNull;
    final progress = next == null
        ? 1.0
        : (rewards.snowflakesTotal - current.snowflakes) / (next.snowflakes - current.snowflakes);
    final friends = [
      for (final l in levels)
        if (l.level <= rewards.castleLevel && l.friend != null) l.friend!,
    ];
    return Scaffold(
      body: NoelBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  BigButton(
                    emoji: '🏠',
                    size: 64,
                    onTap: () {
                      ref.read(voiceProvider).say('go_home');
                      Navigator.of(context).pop();
                    },
                  ),
                  const Spacer(),
                  // 🖼️ Phòng tranh: the coloured pictures.
                  BigButton(
                    key: const Key('castle-gallery'),
                    emoji: '🖼️',
                    size: 64,
                    ring: NoelColors.green,
                    onTap: () {
                      ref.read(voiceProvider).say('game_gallery');
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GalleryScreen()));
                    },
                  ),
                ],
              ),
            ),
            Expanded(child: Center(child: CastleView(level: rewards.castleLevel, width: 320))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0).toDouble(),
                minHeight: 16,
                borderRadius: BorderRadius.circular(8),
                color: NoelColors.gold,
                backgroundColor: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            const SizedBox(height: 8),
            SnowflakeCounter(count: rewards.snowflakesTotal),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: [
                const CharacterView(id: 'elsa', size: 72),
                for (final f in friends) CharacterView(id: f, size: 72),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
