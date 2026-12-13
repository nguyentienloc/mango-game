import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import 'memory_logic.dart';

/// One card on the board, [side] dp square. Face down it shows a red Noel back with a white
/// snowflake; face up the word's picture, or on a word card the English word in big letters.
/// Turning over is a quick 3D flip around the vertical axis.
class MemoryCardView extends StatelessWidget {
  const MemoryCardView({
    super.key,
    required this.index,
    required this.card,
    required this.faceUp,
    required this.matched,
    required this.side,
    required this.onTap,
  });

  final int index;
  final MemoryCard card;
  final bool faceUp;
  final bool matched;
  final double side;
  final VoidCallback onTap;

  static const flipDuration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('memory-card-$index'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: side,
        height: side,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: faceUp ? 1 : 0),
          duration: flipDuration,
          curve: Curves.easeInOut,
          builder: (context, t, _) {
            final front = t >= 0.5;
            // The far half of the turn is drawn mirrored back, so the face reads the right way round.
            final angle = front ? (t - 1) * pi : t * pi;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angle),
              child: front ? _face() : _back(),
            );
          },
        ),
      ),
    );
  }

  BorderRadius get _radius => BorderRadius.circular(side * 0.16);

  List<BoxShadow> get _shadow => [BoxShadow(color: NoelColors.shadow.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))];

  Widget _back() => Container(
        key: const Key('memory-back'),
        decoration: BoxDecoration(
          borderRadius: _radius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [NoelColors.red, NoelColors.deepRed],
          ),
          border: Border.all(color: Colors.white, width: max(3, side * 0.04)),
          boxShadow: _shadow,
        ),
        alignment: Alignment.center,
        child: Icon(Icons.ac_unit, color: Colors.white, size: side * 0.5),
      );

  Widget _face() {
    final item = card.item;
    final image = item.image;
    final Widget content;
    if (card.isWord) {
      content = Padding(
        padding: EdgeInsets.all(side * 0.08),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            item.word,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: side * 0.32, fontWeight: FontWeight.w900, color: NoelColors.ink),
          ),
        ),
      );
    } else {
      final emoji = Text(item.emoji, style: TextStyle(fontSize: side * 0.5));
      content = image == null
          ? emoji
          : Image.asset('content/$image', width: side * 0.78, height: side * 0.78, errorBuilder: (_, _, _) => emoji);
    }
    return Container(
      key: Key('memory-face-$index'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: _radius,
        // Found pairs get a green ring; the ring is drawn over the edge so the picture does not move.
        border: Border.all(color: matched ? NoelColors.green : NoelColors.gold, width: max(3, side * 0.05)),
        boxShadow: matched ? const [BoxShadow(color: NoelColors.glow, blurRadius: 16, spreadRadius: 2)] : _shadow,
      ),
      alignment: Alignment.center,
      child: content,
    );
  }
}
