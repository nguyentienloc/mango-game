import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';

/// For a game screen whose prompt is in English: a child who then does nothing for
/// [helpDelay] hears it again with its meaning in Vietnamese, once per question. Does
/// nothing while Elsa speaks both languages anyway.
mixin PromptHelp<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  static const helpDelay = Duration(seconds: 8);

  Timer? _helpTimer;
  Future<void> Function()? _help;
  int _question = 0;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _helpTimer?.cancel();
    super.dispose();
  }

  /// Runs [say] for a new question asked with phrase [promptId]; the waiting starts when it
  /// is over. [help] is what the child hears if nothing happens.
  Future<void> askThenHelp(String promptId, {required Future<void> Function() say, required Future<void> Function() help}) async {
    cancelHelp();
    final question = _question;
    await say();
    if (!mounted || question != _question || !ref.read(voiceProvider).hasHelp(promptId)) return;
    _help = help;
    _restart();
  }

  /// The question is answered: no more help for it.
  void cancelHelp() {
    _question++;
    _help = null;
    _helpTimer?.cancel();
  }

  /// Any touch means the child is busy: the wait starts over.
  void _onPointer(PointerEvent event) {
    if (_help != null && (event is PointerDownEvent || event is PointerMoveEvent)) _restart();
  }

  void _restart() {
    _helpTimer?.cancel();
    _helpTimer = Timer(helpDelay, () {
      final help = _help;
      _help = null;
      if (help == null || !mounted) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      final inFront = lifecycle == null || lifecycle == AppLifecycleState.resumed;
      if (!inFront || ModalRoute.of(context)?.isCurrent == false) return;
      unawaited(help());
    });
  }
}
