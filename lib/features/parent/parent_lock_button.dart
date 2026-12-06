import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/hold_to_open.dart';
import 'parent_screen.dart';

/// Small lock in the corner: hold for 3 seconds to open the parent area.
class ParentLockButton extends StatelessWidget {
  const ParentLockButton({super.key, required this.hasUpdate});

  final bool hasUpdate;

  static const _size = 56.0;

  @override
  Widget build(BuildContext context) {
    return HoldToOpen(
      key: const Key('parent-lock'),
      size: _size,
      ringColor: NoelColors.deepRed,
      onHeld: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ParentScreen())),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(color: NoelColors.lockBg, shape: BoxShape.circle),
            child: SizedBox.expand(),
          ),
          const Text('🔒', style: TextStyle(fontSize: 24)),
          if (hasUpdate)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                key: const Key('update-dot'),
                width: 12,
                height: 12,
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}
