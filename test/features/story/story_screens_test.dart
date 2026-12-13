import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/app/animation_flags.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/core/screen/screen_orientation.dart';
import 'package:xoai_castle/features/story/night_sky.dart';
import 'package:xoai_castle/features/story/story_end_screen.dart';
import 'package:xoai_castle/features/story/story_grid_screen.dart';
import 'package:xoai_castle/features/story/story_library.dart';
import 'package:xoai_castle/features/story/story_models.dart';
import 'package:xoai_castle/features/story/story_player.dart';
import 'package:xoai_castle/features/story/story_player_screen.dart';
import 'package:xoai_castle/features/story/story_run.dart';
import 'package:xoai_castle/shared/big_button.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart';

const _pick = 'Xoài chọn truyện muốn nghe nào!';
const _bye = 'Hết giờ nghe chuyện rồi, Xoài ngủ ngon nhé!';
const _error = 'Truyện này chưa mở được, mình nghe truyện tiếp nhé!';
const _offline = 'Cần có mạng để nghe chuyện nha!';

const _a = 'aaaaaaaaaaa';
const _b = 'bbbbbbbbbbb';
const _c = 'ccccccccccc';
const _d = 'ddddddddddd';

const _stories = [
  Story(videoId: _a, title: 'Tấm Cám', topic: StoryTopic.fairyVi, duration: Duration(minutes: 10)),
  Story(videoId: _b, title: 'Cô bé quàng khăn đỏ', topic: StoryTopic.fairyVi, duration: Duration(minutes: 8)),
  Story(videoId: _c, title: 'Elsa và Anna đi trượt băng trên hồ', topic: StoryTopic.princess),
  Story(videoId: _d, title: 'The Little Mermaid', topic: StoryTopic.english, duration: Duration(minutes: 12)),
];

const _watch = StorySetup(mode: StoryViewMode.watch);

Finder _card(String videoId) => find.byKey(Key('story-$videoId'));
Finder _order(String videoId) => find.byKey(Key('story-order-$videoId'));
final _home = find.byKey(const Key('story-home'));
final _next = find.byKey(const Key('story-next'));
final _gridHome = find.byKey(const Key('story-grid-home'));
final _playQueue = find.byKey(const Key('story-play-queue'));
final _playPause = find.byKey(const Key('story-playpause'));
final _remaining = find.byKey(const Key('story-remaining'));

class _Env {
  _Env(this.tts, this.players, this.awake, this.probe, this.run, this.dimmer, this.permission, this.background, this.orientation);

  final FakeTts tts;
  final FakeStoryPlayers players;
  final FakeScreenAwake awake;
  final FakeConnectivityProbe probe;
  final StoryRun run;
  final FakeScreenDimmer dimmer;
  final FakeNotificationPermission permission;
  final FakeBackgroundPlayback background;
  final FakeScreenOrientation orientation;

  FakeStoryPlayer get player => players.last;

  int said(String text) => tts.texts.where((t) => t == text).length;

  String get remaining => (find.byKey(const Key('story-remaining')).evaluate().single.widget as Text).data!;

  /// The badge number on a picked card, or null.
  String? order(String videoId) {
    final badge = _order(videoId).evaluate();
    if (badge.isEmpty) return null;
    return (find.descendant(of: _order(videoId), matching: find.byType(Text)).evaluate().single.widget as Text).data;
  }
}

void main() {
  late ContentBundle content;

  setUpAll(() async {
    content = await ContentRepository(FileContentSource('content')).load();
  });

  tearDown(() => WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.resumed));

  /// Frames for route transitions and pending futures (the night sky never settles).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<_Env> pumpGrid(
    WidgetTester tester, {
    StorySetup setup = const StorySetup(),
    bool online = true,
    List<Story> stories = _stories,
    DateTime Function()? now,
    bool grant = true,
  }) async {
    // The app is portrait only (the test surface is 800x600): hold the phone upright
    // unless the test chose a size. Only a video may be turned sideways (see [turn]).
    final view = tester.view.physicalSize / tester.view.devicePixelRatio;
    if (view.width > view.height) {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }
    final tts = FakeTts();
    final players = FakeStoryPlayers();
    final awake = FakeScreenAwake();
    final probe = FakeConnectivityProbe(isOnline: online);
    final dimmer = FakeScreenDimmer();
    final permission = FakeNotificationPermission(grant: grant);
    final background = FakeBackgroundPlayback();
    final orientation = FakeScreenOrientation();
    final run = StoryRun(
      setup: setup,
      library: StoryLibrary(bundled: stories, user: const [], hidden: const {}),
      now: now,
    );
    await tester.pumpWidget(
      testApp(
        content: content,
        tts: tts,
        storyPlayer: players.create,
        connectivity: probe,
        screenAwake: awake,
        screenDimmer: dimmer,
        notificationPermission: permission,
        backgroundPlayback: background,
        screenOrientation: orientation,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StoryGridScreen(run: run))),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    return _Env(tts, players, awake, probe, run, dimmer, permission, background, orientation);
  }

  Future<void> pick(WidgetTester tester, List<String> ids) async {
    for (final id in ids) {
      await tester.ensureVisible(_card(id));
      await tester.pump();
      await tester.tap(_card(id));
      await tester.pump();
    }
  }

  /// Picks [ids] in order and presses ▶: the player is up with the first one loading.
  Future<void> play(WidgetTester tester, _Env env, List<String> ids) async {
    await pick(tester, ids);
    await tester.tap(_playQueue);
    await settle(tester);
    expect(find.byType(StoryPlayerScreen), findsOneWidget);
  }

  /// Stream events arrive after the frame they were emitted in: two frames to see the result.
  Future<void> emit(WidgetTester tester, _Env env, StoryPlayerState s) async {
    env.player.emit(s);
    await tester.pump();
    await tester.pump();
  }

  Future<void> emitPosition(WidgetTester tester, _Env env, Duration d) async {
    env.player.emitPosition(d);
    await tester.pump();
    await tester.pump();
  }

  /// The end screen is up; after its phrase and at least 2 s it goes back to the first route.
  Future<void> expectEndThenHome(WidgetTester tester, _Env env, String phrase) async {
    expect(find.byType(StoryEndScreen), findsOneWidget);
    expect(env.tts.texts.last, phrase);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(StoryEndScreen), findsOneWidget, reason: 'stays at least 2 s');
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.byType(StoryEndScreen), findsNothing);
    expect(find.byType(StoryGridScreen, skipOffstage: false), findsNothing);
    expect(find.byType(StoryPlayerScreen, skipOffstage: false), findsNothing);
    expect(find.text('open'), findsOneWidget);
  }

  void goAway(WidgetTester tester) {
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  void comeBack(WidgetTester tester) {
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  ValueNotifier<bool> snowHidden(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(StoryGridScreen, skipOffstage: false))).read(snowfallHiddenProvider);

  group('picking a playlist', () {
    testWidgets('badges number the cards in tap order; tapping one again takes it out and the rest renumber', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 60), StoryOverrun.finish)));
      expect(env.order(_a), isNull);
      await pick(tester, [_c, _a, _d]);
      expect([env.order(_c), env.order(_a), env.order(_d)], ['1', '2', '3']);
      expect(env.order(_b), isNull);
      await pick(tester, [_c]);
      expect(env.order(_c), isNull);
      expect([env.order(_a), env.order(_d)], ['1', '2']);
      await pick(tester, [_c]);
      expect([env.order(_a), env.order(_d), env.order(_c)], ['1', '2', '3']);
      expect(find.byType(StoryPlayerScreen), findsNothing, reason: 'picking plays nothing yet');
      expect(env.players.players, isEmpty);
    });

    testWidgets('count limit: no more than that many; the other cards dim and a tap only buzzes', (tester) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      double opacity(String id) =>
          tester.widget<Opacity>(find.descendant(of: _card(id), matching: find.byType(Opacity)).first).opacity;

      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(2)));
      expect(opacity(_c), 1);
      await pick(tester, [_a, _b]);
      expect(opacity(_c), lessThan(0.5));
      expect(opacity(_d), lessThan(0.5));
      expect(opacity(_a), 1, reason: 'picked cards stay bright');
      await pick(tester, [_c]);
      expect(env.order(_c), isNull);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      // Taking one out frees a place.
      await pick(tester, [_a, _c]);
      expect([env.order(_b), env.order(_c)], ['1', '2']);
      expect(haptics, hasLength(1));
    });

    testWidgets('▶ is off while nothing is picked', (tester) async {
      final env = await pumpGrid(tester);
      expect(tester.widget<BigButton>(_playQueue).enabled, isFalse);
      await tester.tap(_playQueue);
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsNothing);
      expect(env.players.players, isEmpty);
      await pick(tester, [_a]);
      expect(tester.widget<BigButton>(_playQueue).enabled, isTrue);
      await pick(tester, [_a]);
      expect(tester.widget<BigButton>(_playQueue).enabled, isFalse);
    });

    testWidgets('time limit: any number can be picked, but a story too long for the time left is dimmed', (tester) async {
      const long = Story(videoId: 'eeeeeeeeeee', title: 'Dài', topic: StoryTopic.other, duration: Duration(minutes: 25));
      final env = await pumpGrid(
        tester,
        setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)),
        stories: [..._stories, long],
      );
      await pick(tester, [_a, _b, _c, _d]);
      expect(env.order(_d), '4');
      await pick(tester, ['eeeeeeeeeee']);
      expect(env.order('eeeeeeeeeee'), isNull, reason: '25 min > 10 min left + 10');
    });

    testWidgets('the grid shows a card for a story of every topic (thumbnail fallback included)', (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final stories = [
        for (final (i, t) in StoryTopic.values.indexed)
          Story(videoId: '$i'.padRight(11, 'z'), title: t.label, topic: t, duration: const Duration(minutes: 5)),
      ];
      await pumpGrid(tester, stories: stories);
      expect(tester.takeException(), isNull);
      for (final s in stories) {
        expect(_card(s.videoId), findsOneWidget, reason: s.topic.name);
        expect(find.descendant(of: _card(s.videoId), matching: find.text('📖')), findsOneWidget, reason: 'fallback colour for ${s.topic.name}');
      }
    });

    testWidgets('a double tap on ▶ opens one player', (tester) async {
      final env = await pumpGrid(tester);
      await pick(tester, [_a]);
      final button = tester.widget<BigButton>(_playQueue);
      button.onTap();
      button.onTap();
      await settle(tester);
      expect(env.players.players, hasLength(1));
      expect(env.permission.requests, 1);
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
    });
  });

  testWidgets('count 2: the whole playlist plays in order without the grid, then good night and back home', (tester) async {
    final env = await pumpGrid(tester);
    expect(env.probe.checks, 1);
    expect(env.said(_pick), 1);
    expect(env.remaining, 'Còn 2 truyện');
    for (final s in _stories) {
      expect(_card(s.videoId), findsOneWidget);
    }

    await play(tester, env, [_b, _a]);
    expect(env.players.players, hasLength(1));
    expect(env.player.loaded, [_b], reason: 'in the order picked');
    expect(env.player.controls, isFalse);
    expect(env.player.volumes, [100]);
    expect(env.tts.calls, contains('stop'), reason: 'Elsa stops talking when the playlist starts');
    expect(env.run.session.current?.videoId, _b);
    await emit(tester, env, StoryPlayerState.playing);
    expect(env.run.isPlaying, isTrue);
    expect(find.text('⏸️'), findsOneWidget);
    await emit(tester, env, StoryPlayerState.ended);
    await settle(tester);

    expect(find.byType(StoryPlayerScreen), findsOneWidget, reason: 'straight on to the next story');
    expect(find.byType(StoryGridScreen), findsNothing);
    expect(env.players.players, hasLength(1), reason: 'the same player loads the next story');
    expect(env.player.loaded, [_b, _a]);
    expect(env.player.volumes, [100, 100]);
    expect(env.run.session.listened, 1);
    expect(env.run.session.current?.videoId, _a);
    expect(env.said(_pick), 1, reason: 'Elsa does not ask again between stories');
    expect(find.descendant(of: find.byKey(const Key('story-listen-cover')), matching: find.text('Tấm Cám')), findsOneWidget);

    await emit(tester, env, StoryPlayerState.playing);
    await emit(tester, env, StoryPlayerState.ended);
    await settle(tester);
    expect(env.run.session.listened, 2);
    await expectEndThenHome(tester, env, _bye);
    expect(env.player.disposed, isTrue);
    expect(env.run.isPlaying, isFalse);
  });

  testWidgets('the playlist ends when it runs out, even with stories left in the limit', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
    await play(tester, env, [_a]);
    await emit(tester, env, StoryPlayerState.playing);
    await emit(tester, env, StoryPlayerState.ended);
    await settle(tester);
    expect(env.run.session.listened, 1);
    await expectEndThenHome(tester, env, _bye);
  });

  group('⏭ and 🏠', () {
    testWidgets('⏭ under 60 s: the story does not count and the next one plays', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(seconds: 30));
      await tester.tap(_next);
      await tester.pump();
      await tester.pump();
      expect(env.run.session.listened, 0);
      expect(env.player.loaded, [_a, _b]);
      expect(env.run.session.current?.videoId, _b);
      expect(env.run.session.currentPlayed, Duration.zero);
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
    });

    testWidgets('⏭ after 60 s of play counts the story', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(seconds: 61));
      await tester.tap(_next);
      await tester.pump();
      expect(env.run.session.listened, 1);
      expect(env.run.session.current?.videoId, _b);
    });

    testWidgets('⏭ on the last story ends the sitting and stops the sound', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.tap(_next);
      await tester.pump();
      expect(env.player.pauses, 1);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('🏠 in the player pauses, ends the sitting (a story left after 30 s is not used up) and says good night', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(seconds: 30));
      await tester.tap(_home);
      expect(env.player.pauses, 1);
      expect(env.run.session.listened, 0);
      expect(env.run.session.current, isNull);
      await settle(tester);
      expect(find.byType(StoryGridScreen), findsNothing, reason: 'not back to the grid');
      expect(env.player.loaded, [_a]);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('the back gesture in the player is 🏠', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(env.run.session.current, isNull);
      await expectEndThenHome(tester, env, _bye);
    });
  });

  group('a story that fails', () {
    testWidgets('Elsa says so, it is skipped without using up a story, and the next one plays on a new player', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.error);
      expect(env.tts.texts.last, _error);
      await settle(tester);
      expect(env.players.players, hasLength(2));
      expect(env.players.players.first.disposed, isTrue);
      expect(env.player.loaded, [_b]);
      expect(env.player.audioOnly, isTrue);
      expect(env.run.failedThisRun, {'yt:$_a'});
      expect(env.run.session.listened, 0);
      expect(env.run.session.current?.videoId, _b);
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(env.run.session.listened, 1);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('the last one failing ends the sitting', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.error);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.said(_error), 1);
      expect(env.players.players.every((p) => p.disposed), isTrue);
    });
  });

  testWidgets('a story in the playlist that no longer fits the time left is skipped', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 15), StoryOverrun.finish)));
    await play(tester, env, [_a, _d, _b]);
    await emit(tester, env, StoryPlayerState.playing);
    await tester.pump(const Duration(minutes: 13));
    await emit(tester, env, StoryPlayerState.ended);
    // 2 minutes left: 12 > 2 + 10 is skipped, 8 fits.
    expect(env.player.loaded, [_a, _b]);
  });

  testWidgets('offline: Elsa says the internet is needed and goes back home', (tester) async {
    final env = await pumpGrid(tester, online: false);
    expect(find.byType(StoryGridScreen), findsNothing);
    expect(env.said(_pick), 0);
    await expectEndThenHome(tester, env, _offline);
  });

  testWidgets('🏠 on the grid ends the session', (tester) async {
    final env = await pumpGrid(tester);
    await tester.tap(_gridHome);
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  testWidgets('the back gesture on the grid ends the session', (tester) async {
    final env = await pumpGrid(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  group('time limit mid-playlist', () {
    testWidgets('time 10 min + stop now: at the limit the sound fades to 0, then good night (the rest never plays)', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      expect(env.remaining, 'Còn 10 phút');
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 10));
      expect(env.player.pauses, 0, reason: 'still fading');
      await tester.pump(const Duration(seconds: 6));
      expect(env.player.volumes, [100, 90, 80, 70, 60, 50, 40, 30, 20, 10, 0]);
      expect(env.player.pauses, 1);
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsNothing);
      expect(env.player.loaded, [_a]);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('time + finish: the story playing at the limit plays on; when it ends no next one, good night', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 11));
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      expect(env.player.volumes, [100]);
      expect(env.player.pauses, 0);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(env.player.loaded, [_a]);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('time + finish: a story is cut 10 minutes past the limit', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
      await play(tester, env, [_c]); // length unknown
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 20));
      await tester.pump(const Duration(seconds: 6));
      expect(env.player.volumes.last, 0);
      expect(env.player.pauses, 1);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('time + stop now while the story is still loading: it is paused anyway', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      await play(tester, env, [_a]);
      await tester.pump(const Duration(minutes: 10));
      expect(env.player.pauses, 1);
      expect(env.player.volumes, [100], reason: 'nothing to fade');
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('count mode: a story still playing after 60 minutes is cut, then good night', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(5)));
      await play(tester, env, [_c, _a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 60));
      await tester.pump(const Duration(seconds: 6));
      expect(env.player.pauses, 1);
      await settle(tester);
      expect(env.player.loaded, [_c]);
      await expectEndThenHome(tester, env, _bye);
    });
  });

  testWidgets('time runs out while still picking: good night', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
    await pick(tester, [_a]);
    await tester.pump(const Duration(seconds: 30));
    expect(env.remaining, 'Còn 10 phút', reason: 'minutes round up');
    await tester.pump(const Duration(seconds: 40));
    expect(env.remaining, 'Còn 9 phút');
    await tester.pump(const Duration(minutes: 10));
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  group('listen only: audio player and a dark screen', () {
    testWidgets('audio-only player, no wakelock, dimmed on entry and restored on leaving', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      expect(env.player.audioOnly, isTrue);
      expect(env.awake.enables, 0, reason: 'the screen goes off by itself');
      expect(env.dimmer.dimmed, isTrue);
      expect(env.dimmer.dims, 1);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(env.dimmer.dims, 1, reason: 'stays dim between stories');
      expect(env.dimmer.restores, 0);
      await tester.tap(_home);
      await tester.pump();
      expect(env.dimmer.dimmed, isFalse);
      expect(env.dimmer.restores, 1);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.dimmer.restores, 1);
      expect(env.awake.enables, 0);
    });

    testWidgets('black, Elsa and the title faint, no stars, no snow; the buttons faint but there', (tester) async {
      final env = await pumpGrid(tester);
      expect(snowHidden(tester).value, isFalse);
      await play(tester, env, [_a]);
      final cover = find.byKey(const Key('story-listen-cover'));
      expect(cover, findsOneWidget);
      expect(tester.widget<ColoredBox>(find.descendant(of: cover, matching: find.byType(ColoredBox)).first).color, Colors.black);
      expect(find.descendant(of: find.byType(StoryPlayerScreen), matching: find.byType(NightSky)), findsNothing);
      final faint = find.ancestor(of: find.text('Tấm Cám'), matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(faint.first).opacity, inInclusiveRange(0.25, 0.35));
      final title = tester.widget<Text>(find.text('Tấm Cám'));
      expect(title.style!.color, isNot(Colors.white));
      expect(snowHidden(tester).value, isTrue);
      final controls = tester.widget<Opacity>(find.byKey(const Key('story-dim-controls')));
      expect(controls.opacity, inInclusiveRange(0.45, 0.6));
      for (final b in [_home, _playPause, _next]) {
        expect(find.descendant(of: find.byKey(const Key('story-dim-controls')), matching: b), findsOneWidget);
      }
      await tester.tap(_home);
      await tester.pump();
      expect(snowHidden(tester).value, isFalse);
      await settle(tester);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
    });

    testWidgets('▶ asks for the notification permission first; a refusal still plays', (tester) async {
      final env = await pumpGrid(tester, grant: false);
      await play(tester, env, [_a]);
      expect(env.permission.requests, 1);
      expect(env.player.loaded, [_a]);
    });

    testWidgets('the story plays on in the background and the clock goes on', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 30), StoryOverrun.finish)));
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      final before = env.run.session.elapsed;
      goAway(tester);
      await tester.pump(const Duration(minutes: 1));
      expect(env.player.pauses, 0);
      expect(env.run.isPlaying, isTrue);
      expect(env.run.session.elapsed - before, const Duration(minutes: 1));
      expect(env.run.session.currentPlayed, greaterThanOrEqualTo(const Duration(minutes: 1)));
      comeBack(tester);
      await tester.pump();
      expect(env.player.plays, 0, reason: 'never paused, so nothing to resume');
      expect(find.text('⏸️'), findsOneWidget);
    });

    testWidgets('a story that ends in the background: the next one starts there, Elsa stays quiet', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(seconds: 30));
      await emit(tester, env, StoryPlayerState.ended);
      expect(env.player.loaded, [_a, _b]);
      expect(env.run.isLoading, isTrue);
      final before = env.run.session.elapsed;
      await tester.pump(const Duration(seconds: 10));
      expect(env.run.session.elapsed - before, const Duration(seconds: 10), reason: 'loading counts in the background');
      await emit(tester, env, StoryPlayerState.playing);
      expect(env.player.pauses, 0);
      expect(env.said(_pick), 1);
      comeBack(tester);
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
    });

    testWidgets('a story that fails in the background: Elsa says nothing and the next one starts', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      goAway(tester);
      await tester.pump();
      await emit(tester, env, StoryPlayerState.error);
      await tester.pump();
      expect(env.said(_error), 0);
      expect(env.players.players, hasLength(2));
      expect(env.player.loaded, [_b]);
    });

    testWidgets('the last story fails in the background: good night once back, nothing said while away', (tester) async {
      final env = await pumpGrid(tester, stories: [_stories.first]);
      await play(tester, env, [_a]);
      goAway(tester);
      await tester.pump();
      await emit(tester, env, StoryPlayerState.error);
      await tester.pump(const Duration(seconds: 6));
      expect(env.said(_error), 0);
      expect(env.run.failedThisRun, {'yt:$_a'});
      expect(env.dimmer.dimmed, isFalse);
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.said(_error), 0);
    });

    testWidgets('time + stop now runs out in the background: fade, stop; good night once back', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 6));
      expect(env.player.volumes, [100, 90, 80, 70, 60, 50, 40, 30, 20, 10, 0]);
      expect(env.player.pauses, 1);
      expect(env.run.isPlaying, isFalse);
      expect(env.run.session.current, isNull);
      expect(env.player.loaded, [_a]);
      expect(env.said(_bye), 0, reason: 'Elsa says nothing in the background');
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('count limit: the last story ends in the background; good night once back', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(1)));
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(minutes: 2));
      await emit(tester, env, StoryPlayerState.ended);
      await tester.pump(const Duration(seconds: 1));
      expect(env.run.session.listened, 1);
      expect(env.run.isPlaying, isFalse);
      expect(env.player.loaded, [_a], reason: 'no next story');
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('paused in the background: 10 minutes later the sitting has expired', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      final env = await pumpGrid(tester, now: () => now);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      now = now.add(const Duration(minutes: 30));
      await tester.pump(const Duration(seconds: 5));
      await emit(tester, env, StoryPlayerState.paused);
      final elapsed = env.run.session.elapsed;
      await tester.pump(const Duration(minutes: 1));
      expect(env.run.session.elapsed, elapsed, reason: 'paused in the background: the clock stands');
      now = now.add(const Duration(minutes: 10));
      comeBack(tester);
      await tester.pump();
      expect(env.player.volumes, [100], reason: 'no fade');
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsNothing);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('playing in the background for longer than 10 minutes does not expire the sitting', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)), now: () => now);
      await play(tester, env, [_c]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      now = now.add(const Duration(minutes: 25));
      await tester.pump(const Duration(seconds: 5));
      comeBack(tester);
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      expect(env.run.expired, isFalse);
    });

    testWidgets('a story that finishes loading in the background plays on', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      goAway(tester);
      await tester.pump();
      await emit(tester, env, StoryPlayerState.playing);
      expect(env.player.pauses, 0);
      expect(env.run.isPlaying, isTrue);
    });

    testWidgets('stuck buffering in the background: the clock goes on; after 2 minutes pause; 10 minutes later the sitting ends', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_c]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(seconds: 10));
      await emit(tester, env, StoryPlayerState.loading);
      final before = env.run.session.elapsed;
      await tester.pump(const Duration(minutes: 1));
      expect(env.run.session.elapsed - before, greaterThanOrEqualTo(const Duration(seconds: 59)), reason: 'buffering counts');
      expect(env.player.pauses, 0);
      await tester.pump(const Duration(seconds: 62));
      expect(env.player.pauses, 1, reason: 'stuck for 2 minutes: paused');
      expect(env.run.isLoading, isFalse);
      final stalledAt = env.run.session.elapsed;
      await tester.pump(const Duration(minutes: 9));
      expect(env.run.session.elapsed, stalledAt, reason: 'the clock stands once stalled');
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      await tester.pump(const Duration(minutes: 1, seconds: 2));
      expect(env.run.expired, isTrue, reason: 'expired from the timer while still away');
      expect(env.run.session.current, isNull, reason: 'the story was stopped');
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('stalled in the background, back in front ▶ tries again', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_c]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await emit(tester, env, StoryPlayerState.loading);
      await tester.pump(const Duration(minutes: 2, seconds: 2));
      comeBack(tester);
      await settle(tester);
      expect(find.text('▶️'), findsOneWidget);
      await tester.tap(_playPause);
      await tester.pump();
      await tester.pump();
      expect(env.player.plays, 1);
      expect(env.run.isPlaying, isTrue);
    });

    testWidgets('time + stop now still cuts a story that is buffering in the background', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 9, seconds: 30));
      goAway(tester);
      await emit(tester, env, StoryPlayerState.loading);
      await tester.pump(const Duration(seconds: 40));
      expect(env.player.pauses, 1);
      expect(env.player.volumes, [100], reason: 'nothing playing to fade');
      expect(env.run.session.current, isNull);
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });
  });

  group('foreground service (listen only)', () {
    testWidgets('starts with the title when the story starts; kept and re-titled across the queue; off at the end', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_a, _b]);
      expect(env.background.starts, ['Tấm Cám']);
      await emit(tester, env, StoryPlayerState.playing);
      expect(env.background.starts, ['Tấm Cám'], reason: 'already running');
      await emit(tester, env, StoryPlayerState.ended);
      expect(env.background.starts, ['Tấm Cám', 'Cô bé quàng khăn đỏ']);
      expect(env.background.stops, 0, reason: 'not stopped between stories');
      expect(env.background.running, isTrue);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(env.background.running, isFalse);
      expect(env.background.stops, 1);
    });

    testWidgets('⏭ keeps it running; a story that fails keeps it for the next one', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_a, _b, _c]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.tap(_next);
      await settle(tester);
      expect(env.background.starts, ['Tấm Cám', 'Cô bé quàng khăn đỏ']);
      await emit(tester, env, StoryPlayerState.error);
      await settle(tester);
      expect(env.background.starts.last, 'Elsa và Anna đi trượt băng trên hồ');
      expect(env.background.stops, 0);
      expect(env.background.running, isTrue);
    });

    testWidgets('the last story failing stops it', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.error);
      await settle(tester);
      await tester.pump(const Duration(seconds: 6));
      expect(env.background.running, isFalse);
    });

    testWidgets('⏸ stops it; ▶ starts it again', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.tap(_playPause);
      await tester.pump();
      await tester.pump();
      expect(env.background.running, isFalse);
      await tester.tap(_playPause);
      await tester.pump();
      await tester.pump();
      expect(env.background.running, isTrue);
      expect(env.background.starts, ['Tấm Cám', 'Tấm Cám']);
    });

    testWidgets('🏠 stops it', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.tap(_home);
      await settle(tester);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(env.background.running, isFalse);
      expect(env.background.stops, 1);
    });

    testWidgets('leaving the screen (disposed) stops it', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pumpWidget(const SizedBox());
      expect(env.background.running, isFalse);
      expect(env.background.stops, 1);
    });

    testWidgets('stuck buffering in the background for 2 minutes: paused and the service stops', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await play(tester, env, [_c]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await emit(tester, env, StoryPlayerState.loading);
      await tester.pump(const Duration(minutes: 1));
      expect(env.background.running, isTrue);
      await tester.pump(const Duration(seconds: 62));
      expect(env.player.pauses, 1);
      expect(env.background.running, isFalse);
    });

    testWidgets('time + stop now: stopped once the fade is done', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      await play(tester, env, [_c]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(env.background.running, isFalse);
    });

    testWidgets('watch mode never starts it', (tester) async {
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await tester.tap(_home);
      await settle(tester);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(env.background.starts, isEmpty);
      expect(env.background.stops, 0);
    });
  });

  group('video', () {
    testWidgets('the YouTube view, the screen kept on, nothing dimmed, no permission asked', (tester) async {
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a, _b]);
      expect(env.player.audioOnly, isFalse);
      expect(env.awake.on, isTrue);
      expect(env.dimmer.dims, 0);
      expect(env.permission.requests, 0);
      expect(find.byKey(const Key('story-listen-cover')), findsNothing);
      expect(find.byKey(const Key('fake-story-video')), findsOneWidget);
      expect(snowHidden(tester).value, isFalse);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(env.awake.on, isTrue, reason: 'still on between stories');
      await tester.tap(_home);
      await tester.pump();
      expect(env.awake.on, isFalse);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.awake.enables, 1);
    });

    testWidgets('in the background the video pauses and the clock stops; back in front it waits for ▶', (tester) async {
      final env = await pumpGrid(
        tester,
        setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish), mode: StoryViewMode.watch),
      );
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      final before = env.run.session.elapsed;
      goAway(tester);
      await tester.pump(const Duration(minutes: 5));
      expect(env.player.pauses, 1);
      expect(env.run.isPlaying, isFalse);
      expect(env.run.session.elapsed, before);
      comeBack(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(env.player.plays, 0);
      expect(find.text('▶️'), findsOneWidget);
      await tester.tap(_playPause);
      await tester.pump();
      expect(env.player.plays, 1);
      expect(env.run.isPlaying, isTrue);
      await tester.tap(_playPause);
      await tester.pump();
      expect(env.player.pauses, 2);
    });

    testWidgets('a video that starts playing while the app is hidden is paused again', (tester) async {
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a]);
      goAway(tester);
      await tester.pump();
      expect(env.player.pauses, 1);
      await emit(tester, env, StoryPlayerState.playing);
      expect(env.player.pauses, 2);
      expect(env.run.isPlaying, isFalse);
      comeBack(tester);
      await tester.pump();
      expect(env.player.plays, 0);
    });

    testWidgets('in a story, away 20 minutes: back in front the story stops and good night', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      final env = await pumpGrid(tester, setup: _watch, now: () => now);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump();
      now = now.add(const Duration(minutes: 20));
      comeBack(tester);
      await tester.pump();
      expect(env.player.pauses, greaterThanOrEqualTo(2), reason: 'paused on hide and again on the stop');
      expect(env.player.volumes, [100], reason: 'no fade');
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsNothing);
      expect(env.awake.on, isFalse);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('the snow holds still while the video plays and falls again after', (tester) async {
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a, _b]);
      final paused = ProviderScope.containerOf(tester.element(find.byType(StoryPlayerScreen))).read(snowfallPausedProvider);
      expect(paused.value, isFalse, reason: 'still loading');
      await emit(tester, env, StoryPlayerState.playing);
      expect(paused.value, isTrue);
      await emit(tester, env, StoryPlayerState.paused);
      expect(paused.value, isFalse);
      await emit(tester, env, StoryPlayerState.playing);
      expect(paused.value, isTrue);
      await emit(tester, env, StoryPlayerState.ended);
      expect(paused.value, isFalse, reason: 'the next story is loading');
      await emit(tester, env, StoryPlayerState.playing);
      expect(paused.value, isTrue);
      await tester.tap(_home);
      await tester.pump();
      expect(paused.value, isFalse);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('taps on the video do nothing', (tester) async {
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      final video = find.byKey(const Key('fake-story-video'));
      expect(video.hitTestable(), findsNothing);
      await tester.tapAt(tester.getCenter(video));
      await tester.pump();
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      expect(env.player.pauses, 0);
    });
  });

  group('progress bar', () {
    final progress = find.byKey(const Key('story-progress'));

    double value(WidgetTester tester) => tester.widget<LinearProgressIndicator>(progress).value!;

    for (final mode in StoryViewMode.values) {
      testWidgets('shows position / duration in ${mode.name} mode and takes no touches', (tester) async {
        final env = await pumpGrid(tester, setup: StorySetup(mode: mode));
        await play(tester, env, [_a]);
        env.player.knownDuration = const Duration(minutes: 10);
        await emit(tester, env, StoryPlayerState.playing);
        await tester.pump();
        await emitPosition(tester, env, const Duration(minutes: 5));
        expect(value(tester), closeTo(0.5, 0.001));
        await emitPosition(tester, env, const Duration(minutes: 7, seconds: 30));
        expect(value(tester), closeTo(0.75, 0.001));
        expect(progress.hitTestable(), findsNothing);
      });
    }

    testWidgets('hidden while the length is unknown; back to the start for the next story', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_c, _a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump();
      await emitPosition(tester, env, const Duration(minutes: 1));
      expect(progress, findsNothing);
      await emit(tester, env, StoryPlayerState.ended);
      await tester.pump();
      expect(value(tester), 0);
    });
  });

  group('time + finish, paused after the limit', () {
    const setup = StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish));

    testWidgets('paused for 30 s after the limit: the story ends and good night', (tester) async {
      final env = await pumpGrid(tester, setup: setup);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 10, seconds: 5));
      await tester.tap(_playPause);
      await tester.pump();
      expect(env.player.pauses, 1);
      await tester.pump(const Duration(seconds: 25));
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsNothing);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('paused before the limit, the 30 s count only starts at the limit', (tester) async {
      final env = await pumpGrid(tester, setup: setup);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 9, seconds: 50));
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 30));
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 15));
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('playing again within 30 s goes on', (tester) async {
      final env = await pumpGrid(tester, setup: setup);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 10, seconds: 5));
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 20));
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 20));
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 20));
      expect(find.byType(StoryPlayerScreen), findsOneWidget, reason: 'each pause is under 30 s');
      expect(env.player.plays, 1);
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
    });

    testWidgets('the +10 min cap also cuts a paused story', (tester) async {
      final env = await pumpGrid(tester, setup: setup);
      await play(tester, env, [_c]);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 19, seconds: 50));
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 15));
      await settle(tester);
      expect(find.byType(StoryEndScreen), findsOneWidget, reason: 'cut at the cap after only ~10 s paused');
      await expectEndThenHome(tester, env, _bye);
    });
  });

  group('video sideways', () {
    final overlay = find.byKey(const Key('story-landscape-overlay'));
    final shield = find.byKey(const Key('story-touch-shield'));
    final video = find.byKey(const Key('fake-story-video'));

    double overlayOpacity(WidgetTester tester) => tester.widget<AnimatedOpacity>(overlay).opacity;

    bool allowsLandscape(List<DeviceOrientation> o) =>
        o.contains(DeviceOrientation.landscapeLeft) || o.contains(DeviceOrientation.landscapeRight);

    /// The phone turned sideways (or back) while the player is up.
    Future<void> turn(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pump();
      await tester.pump();
    }

    testWidgets('watch mode lets the phone turn sideways; portrait only again after 🏠', (tester) async {
      final env = await pumpGrid(tester, setup: _watch);
      expect(env.orientation.calls, isEmpty, reason: 'the grid stays portrait');
      await play(tester, env, [_a, _b]);
      expect(env.orientation.calls, [portraitOrLandscape]);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(env.orientation.calls, hasLength(1), reason: 'unchanged between stories');
      await tester.tap(_home);
      await tester.pump();
      expect(env.orientation.current, portraitOnly);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.orientation.calls, [portraitOrLandscape, portraitOnly]);
    });

    testWidgets('portrait only again when the playlist ends by itself, and when the player is torn down', (tester) async {
      var env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a]);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(find.byType(StoryEndScreen), findsOneWidget);
      expect(env.orientation.calls, [portraitOrLandscape, portraitOnly]);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);

      await tester.pumpWidget(const SizedBox());
      env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a]);
      await tester.pumpWidget(const SizedBox());
      expect(env.orientation.calls, [portraitOrLandscape, portraitOnly]);
    });

    testWidgets('listen mode never allows sideways', (tester) async {
      final env = await pumpGrid(tester);
      await play(tester, env, [_a, _b]);
      await emit(tester, env, StoryPlayerState.playing);
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      await tester.tap(_home);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.orientation.calls.where(allowsLandscape), isEmpty);
      expect(env.orientation.current, portraitOnly);
    });

    testWidgets('sideways (640x360): the video fills the screen; only 🏠 and ⏸ on top, gone after 3 s, back on a tap', (tester) async {
      addTearDown(tester.view.reset);
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a, _b]);
      env.player.knownDuration = const Duration(minutes: 10);
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump();
      await emitPosition(tester, env, const Duration(minutes: 1));
      expect(find.byKey(const Key('story-progress')), findsOneWidget, reason: 'portrait shows the progress');
      await turn(tester, const Size(640, 360));
      expect(tester.takeException(), isNull);

      expect(tester.getRect(video), const Rect.fromLTWH(0, 0, 640, 360), reason: 'the whole screen');
      expect(find.byKey(const Key('story-progress')), findsNothing);
      expect(_next, findsNothing);
      expect(overlayOpacity(tester), 1);
      for (final b in [_home, _playPause]) {
        final r = tester.getRect(b);
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.top, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(640));
        expect(r.bottom, lessThanOrEqualTo(360));
      }
      expect(find.text('⏸️'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2900));
      expect(overlayOpacity(tester), 1);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 400));
      expect(overlayOpacity(tester), 0, reason: 'hidden 3 s after showing');
      expect(find.ancestor(of: _playPause, matching: find.byWidgetPredicate((w) => w is IgnorePointer && w.ignoring)), findsWidgets,
          reason: 'a hidden button cannot be pressed');

      // A tap on the video only brings the buttons back; it never reaches the video.
      await tester.tapAt(const Offset(480, 270));
      await tester.pump();
      expect(overlayOpacity(tester), 1);
      expect(env.player.plays + env.player.pauses, 0);
      expect(find.ancestor(of: video, matching: find.byWidgetPredicate((w) => w is IgnorePointer && w.ignoring)), findsWidgets);
      expect(tester.hitTestOnBinding(const Offset(480, 270)).path.any((e) => e.target == tester.renderObject(shield)), isTrue);

      // ⏸ works while shown and keeps the buttons up for another 3 s.
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(_playPause);
      await tester.pump();
      expect(env.player.pauses, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(overlayOpacity(tester), 1);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(overlayOpacity(tester), 0);
    });

    testWidgets('turning back upright shows the normal controls again', (tester) async {
      addTearDown(tester.view.reset);
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a, _b]);
      await turn(tester, const Size(640, 360));
      expect(_next, findsNothing);
      await turn(tester, const Size(360, 640));
      expect(tester.takeException(), isNull);
      expect(_next, findsOneWidget);
      expect(overlay, findsNothing);
      await tester.tap(_next);
      await tester.pump();
      expect(env.player.loaded, [_a, _b]);
    });

    testWidgets('🏠 from sideways ends with good night, no overflow', (tester) async {
      addTearDown(tester.view.reset);
      final env = await pumpGrid(tester, setup: _watch);
      await play(tester, env, [_a]);
      await turn(tester, const Size(640, 360));
      await tester.tap(_home);
      await tester.pump();
      expect(env.orientation.current, portraitOnly);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(StoryEndScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await turn(tester, const Size(360, 640));
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(find.text('open'), findsOneWidget);
    });
  });

  testWidgets('fits a 360x640 phone: grid with ▶, player (both modes) and end screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var env = await pumpGrid(tester);
    expect(tester.takeException(), isNull);
    for (final id in [_a, _b]) {
      final r = tester.getRect(_card(id));
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(360));
    }
    expect(tester.getRect(_remaining).right, lessThanOrEqualTo(360));
    expect(tester.getRect(_playQueue).bottom, lessThanOrEqualTo(640));
    await pick(tester, [_a, _b]);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(_order(_a)).right, lessThanOrEqualTo(360));
    await tester.tap(_playQueue);
    await settle(tester);
    expect(tester.takeException(), isNull);
    for (final b in [_playPause, _home, _next]) {
      final r = tester.getRect(b);
      expect(r.bottom, lessThanOrEqualTo(640));
      expect(r.right, lessThanOrEqualTo(360));
      expect(r.left, greaterThanOrEqualTo(0));
    }
    await tester.pumpWidget(const SizedBox());

    env = await pumpGrid(tester, setup: _watch);
    await play(tester, env, [_d]);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(_playPause).bottom, lessThanOrEqualTo(640));
    expect(tester.getRect(_next).right, lessThanOrEqualTo(360));
    await tester.tap(_home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(StoryEndScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
  });

  group('away from the app while picking', () {
    testWidgets('away 10 minutes: the sitting ends while away; back in front good night and home', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      final env = await pumpGrid(tester, now: () => now);
      goAway(tester);
      now = now.add(const Duration(minutes: 9));
      await tester.pump(const Duration(seconds: 1));
      expect(env.run.expired, isFalse);
      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(env.run.expired, isTrue, reason: 'noticed by the timer, not only on coming back');
      await tester.pump(const Duration(seconds: 3));
      expect(env.said(_bye), 0, reason: 'nothing is said in the background');
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('away 5 minutes: the sitting goes on', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      await pumpGrid(tester, now: () => now);
      goAway(tester);
      now = now.add(const Duration(minutes: 5));
      comeBack(tester);
      await settle(tester);
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(StoryGridScreen), findsOneWidget);
      expect(find.byType(StoryEndScreen), findsNothing);
    });
  });

  testWidgets('the end screen built while the app is away says nothing and still goes home', (tester) async {
    final tts = FakeTts();
    await tester.pumpWidget(
      testApp(
        content: content,
        tts: tts,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StoryEndScreen(reason: StoryEndReason.finished)),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    goAway(tester);
    // No frames run in the background; force the one that builds the screen.
    tester.binding.scheduleForcedFrame();
    await tester.pump();
    expect(find.byType(StoryEndScreen, skipOffstage: false), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    comeBack(tester);
    await settle(tester);
    expect(find.byType(StoryEndScreen), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(tts.texts, isEmpty);
  });
}
