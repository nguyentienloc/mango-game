import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import 'coloring_palette_ui.dart';

/// The ten big crayons in two rows of five; the chosen one is bigger with a gold ring.
class PaletteBar extends StatelessWidget {
  const PaletteBar({super.key, required this.selected, required this.onPick});

  final String? selected;
  final ValueChanged<ColoringColor> onPick;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // Five per row with 10 dp between, at most 58 dp each.
        final size = min(58.0, (c.maxWidth - 4 * 10) / 5);
        Widget swatch(ColoringColor color) {
          final chosen = color.id == selected;
          return GestureDetector(
            key: Key('coloring-color-${color.id}'),
            onTap: () => onPick(color),
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: chosen ? size : size * 0.82,
                  height: chosen ? size : size * 0.82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.color,
                    border: Border.all(
                      color: chosen ? NoelColors.gold : (color.id == 'white' ? const Color(0xFFB0BEC5) : Colors.white),
                      width: chosen ? 5 : 3,
                    ),
                    boxShadow: [
                      BoxShadow(color: NoelColors.shadow.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: chosen ? Icon(Icons.check, color: color.id == 'white' || color.id == 'yellow' ? NoelColors.ink : Colors.white, size: size * 0.45) : null,
                ),
              ),
            ),
          );
        }

        Widget row(Iterable<ColoringColor> colors) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, color) in colors.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  swatch(color),
                ],
              ],
            );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [row(coloringPalette.take(5)), const SizedBox(height: 8), row(coloringPalette.skip(5))],
        );
      },
    );
  }
}
