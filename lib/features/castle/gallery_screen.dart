import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/content/coloring.dart';
import '../../shared/big_button.dart';
import '../../shared/noel_background.dart';
import '../games/coloring/coloring_picture.dart';

/// 🖼️ Phòng tranh in the castle: every coloured picture; a tap shows it big.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  bool _saidEmpty = false;

  void _show(ColoringPage page, Map<String, String> fills) {
    showDialog<void>(
      context: context,
      barrierColor: NoelColors.shadow.withValues(alpha: 0.8),
      builder: (context) => GestureDetector(
        key: const Key('gallery-view'),
        onTap: () => Navigator.of(context).pop(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: NoelColors.gold, width: 6),
              ),
              child: ColoringPicture(page: page, fills: fills),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = ref.watch(contentProvider).coloring;
    final saved = ref.watch(coloredPagesProvider);
    final colored = [
      for (final p in pages)
        if (saved.value?[p.id] case final fills?) (p, fills),
    ];
    if (saved.hasValue && colored.isEmpty && !_saidEmpty) {
      _saidEmpty = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(voiceProvider).say('gallery_empty');
      });
    }
    return Scaffold(
      body: NoelBackground(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  BigButton(
                    key: const Key('gallery-back'),
                    emoji: '🏰',
                    size: 56,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        '🖼️ Phòng tranh',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: NoelColors.onSky),
                      ),
                    ),
                  ),
                  const SizedBox(width: 56),
                ],
              ),
            ),
            Expanded(
              child: !saved.hasValue
                  ? const Center(child: CircularProgressIndicator())
                  : colored.isEmpty
                      ? const Center(
                          key: Key('gallery-empty'),
                          child: Text('🎨', style: TextStyle(fontSize: 96)),
                        )
                      : LayoutBuilder(
                          builder: (context, c) => GridView.count(
                            crossAxisCount: (c.maxWidth / 180).floor().clamp(2, 5),
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            children: [
                              for (final (page, fills) in colored)
                                GestureDetector(
                                  key: Key('gallery-page-${page.id}'),
                                  onTap: () => _show(page, fills),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(color: NoelColors.gold, width: 4),
                                    ),
                                    child: ColoringPicture(page: page, fills: fills, thin: true),
                                  ),
                                ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
