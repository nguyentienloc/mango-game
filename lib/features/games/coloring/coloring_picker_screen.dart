import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/content/coloring.dart';
import '../../../shared/big_button.dart';
import '../../../shared/noel_background.dart';
import 'coloring_picture.dart';
import 'coloring_screen.dart';

/// 🎨: pick the mode (🖌️ free or 👸 as Elsa says) and a picture; coloured pictures show as coloured.
class ColoringPickerScreen extends ConsumerStatefulWidget {
  const ColoringPickerScreen({super.key});

  @override
  ConsumerState<ColoringPickerScreen> createState() => _ColoringPickerScreenState();
}

class _ColoringPickerScreenState extends ConsumerState<ColoringPickerScreen> {
  bool _guided = false;

  /// True from the tap until the picture is pushed; further taps can't stack a second screen.
  bool _opening = false;

  /// Set when we pop ourselves (🏠): that says its own phrase.
  bool _leavingByUs = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(voiceProvider).say('coloring_pick');
    });
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop && !_leavingByUs) ref.read(voiceProvider).say('go_home');
  }

  void _setMode(bool guided) {
    setState(() => _guided = guided);
    ref.read(voiceProvider).say(guided ? 'coloring_mode_guided' : 'coloring_mode_free');
  }

  Future<void> _open(ColoringPage page) async {
    if (_opening) return;
    _opening = true;
    try {
      final saved = await ref.read(coloredPagesProvider.future).catchError((Object _) => const <String, Map<String, String>>{});
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ColoringScreen(page: page, guided: _guided, saved: saved[page.id] ?? const {}),
      ));
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = ref.watch(contentProvider).coloring;
    final saved = ref.watch(coloredPagesProvider).value ?? const {};
    Widget mode(String emoji, bool guided) => BigButton(
          key: Key(guided ? 'coloring-mode-guided' : 'coloring-mode-free'),
          emoji: emoji,
          size: _guided == guided ? 64 : 52,
          ring: _guided == guided ? NoelColors.gold : NoelColors.green,
          enabled: _guided == guided,
          onTap: () => _setMode(guided),
        );
    return PopScope(
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        body: NoelBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    BigButton(
                      emoji: '🏠',
                      size: 56,
                      onTap: () {
                        _leavingByUs = true;
                        ref.read(voiceProvider).say('go_home');
                        Navigator.of(context).pop();
                      },
                    ),
                    const Spacer(),
                    SizedBox(height: 64, child: Center(child: mode('🖌️', false))),
                    const SizedBox(width: 12),
                    SizedBox(height: 64, child: Center(child: mode('👸', true))),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) => GridView.count(
                    // Two columns on a phone, more on a wide screen.
                    crossAxisCount: (c.maxWidth / 180).floor().clamp(2, 5),
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      for (final page in pages)
                        GestureDetector(
                          key: Key('coloring-page-${page.id}'),
                          onTap: () => _open(page),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: saved.containsKey(page.id) ? NoelColors.gold : Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(color: NoelColors.shadow.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3)),
                              ],
                            ),
                            child: ColoringPicture(page: page, fills: saved[page.id] ?? const {}, thin: true),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
