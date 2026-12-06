import 'package:flutter/material.dart';

/// A grown-up's gate: [onHeld] runs after the finger stays on [child] for
/// [hold], while a progress ring fills around it. Letting go early or sliding
/// off cancels it silently; a quick tap (under [tapMax]) calls [onTap] instead,
/// e.g. so Elsa can say how it opens.
class HoldToOpen extends StatefulWidget {
  const HoldToOpen({
    super.key,
    required this.size,
    required this.onHeld,
    required this.child,
    this.onTap,
    this.ringColor = Colors.white,
    this.strokeWidth = 4,
    this.hold = const Duration(seconds: 3),
  });

  /// Released sooner than this (and not slid off): a tap.
  static const tapMax = Duration(milliseconds: 400);

  /// The square the gate takes; the ring is drawn on its edge.
  final double size;
  final VoidCallback onHeld;
  final VoidCallback? onTap;
  final Widget child;
  final Color ringColor;
  final double strokeWidth;
  final Duration hold;

  @override
  State<HoldToOpen> createState() => _HoldToOpenState();
}

class _HoldToOpenState extends State<HoldToOpen> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: widget.hold)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _down = false;
        _hold.reset();
        widget.onHeld();
      }
    });

  /// The finger went down here and has not slid off (or completed the hold) since.
  bool _down = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _cancel() {
    _down = false;
    _hold.reset();
  }

  void _up() {
    final tap = _down && _hold.isAnimating && _hold.value * widget.hold.inMicroseconds < HoldToOpen.tapMax.inMicroseconds;
    _cancel();
    if (tap) widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        _down = true;
        _hold.forward(from: 0);
      },
      // The pointer stays captured after it leaves, so check the bounds ourselves.
      onPointerMove: (e) {
        if (_down && !(Offset.zero & Size.square(widget.size)).contains(e.localPosition)) _cancel();
      },
      onPointerUp: (_) => _up(),
      onPointerCancel: (_) => _cancel(),
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            widget.child,
            IgnorePointer(
              child: SizedBox.square(
                dimension: widget.size,
                child: AnimatedBuilder(
                  animation: _hold,
                  builder: (context, _) => CircularProgressIndicator(
                    value: _hold.value,
                    color: widget.ringColor,
                    backgroundColor: Colors.transparent,
                    strokeWidth: widget.strokeWidth,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
