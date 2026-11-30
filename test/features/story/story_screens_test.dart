import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/app/animation_flags.dart';
import 'package:xoai_castle/core/content/content_repository.dart';
import 'package:xoai_castle/core/content/file_content_source.dart';
import 'package:xoai_castle/core/content/models.dart';
import 'package:xoai_castle/features/story/story_end_screen.dart';
import 'package:xoai_castle/features/story/story_grid_screen.dart';
import 'package:xoai_castle/features/story/story_library.dart';
import 'package:xoai_castle/features/story/story_models.dart';
import 'package:xoai_castle/features/story/story_player.dart';
import 'package:xoai_castle/features/story/story_player_screen.dart';
import 'package:xoai_castle/features/story/story_run.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart';

const _pick = 'Xoài chọn truyện muốn nghe nào!';
const _bye = 'Hết giờ nghe chuyện rồi, Xoài ngủ ngon nhé!';
const _error = 'Truyện này chưa mở được, Xoài chọn truyện khác nha!';
const _offline = 'Cần có mạng để nghe chuyện nha!';

const _stories = [
  Story(videoId: 'aaaaaaaaaaa', title: 'Tấm Cám', topic: StoryTopic.fairyVi, duration: Duration(minutes: 10)),
  Story(videoId: 'bbbbbbbbbbb', title: 'Cô bé quàng khăn đỏ', topic: StoryTopic.fairyVi, duration: Duration(minutes: 8)),
  Story(videoId: 'ccccccccccc', title: 'Elsa và Anna đi trượt băng trên hồ', topic: StoryTopic.princess),
  Story(videoId: 'ddddddddddd', title: 'The Little Mermaid', topic: StoryTopic.english, duration: Duration(minutes: 12)),
];

Finder _card(String videoId) => find.byKey(Key('story-$videoId'));
final _home = find.byKey(const Key('story-home'));
final _gridHome = find.byKey(const Key('story-grid-home'));
final _playPause = find.byKey(const Key('story-playpause'));
final _remaining = find.byKey(const Key('story-remaining'));

class _Env {
  _Env(this.tts, this.players, this.awake, this.probe, this.run, this.bg);

  final FakeTts tts;
  final FakeStoryPlayers players;
  final FakeScreenAwake awake;
  final FakeConnectivityProbe probe;
  final StoryRun run;
  final FakeBackgroundPlayback bg;

  FakeStoryPlayer get player => players.last;

  int said(String text) => tts.texts.where((t) => t == text).length;

  String get remaining => (find.byKey(const Key('story-remaining')).evaluate().single.widget as Text).data!;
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
  }) async {
    final tts = FakeTts();
    final players = FakeStoryPlayers();
    final awake = FakeScreenAwake();
    final probe = FakeConnectivityProbe(isOnline: online);
    final bg = FakeBackgroundPlayback();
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
        backgroundPlayback: bg,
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
    return _Env(tts, players, awake, probe, run, bg);
  }

  Future<void> openStory(WidgetTester tester, _Env env, String videoId) async {
    await tester.tap(_card(videoId));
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
    expect(find.byType(StoryGridScreen), findsNothing);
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

  testWidgets('count 2: two stories end naturally, then good night and back home', (tester) async {
    final env = await pumpGrid(tester);
    expect(env.probe.checks, 1);
    expect(env.said(_pick), 1);
    expect(env.remaining, 'Còn 2 truyện');
    for (final s in _stories) {
      expect(_card(s.videoId), findsOneWidget);
    }

    await openStory(tester, env, 'aaaaaaaaaaa');
    expect(env.player.loaded, ['aaaaaaaaaaa']);
    expect(env.player.controls, isFalse);
    expect(env.player.volumes, [100]);
    expect(env.awake.on, isTrue);
    expect(env.tts.calls, contains('stop'), reason: 'Elsa stops talking when the story starts');
    await emit(tester, env, StoryPlayerState.playing);
    expect(env.run.isPlaying, isTrue);
    expect(find.text('⏸️'), findsOneWidget);
    await emit(tester, env, StoryPlayerState.ended);
    await settle(tester);

    expect(find.byType(StoryPlayerScreen), findsNothing);
    expect(env.players.players.first.disposed, isTrue);
    expect(env.awake.on, isFalse);
    expect(env.run.isPlaying, isFalse);
    expect(env.remaining, 'Còn 1 truyện');
    expect(env.said(_pick), 2, reason: 'back on the grid Elsa asks again');

    await openStory(tester, env, 'bbbbbbbbbbb');
    await emit(tester, env, StoryPlayerState.playing);
    await emit(tester, env, StoryPlayerState.ended);
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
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

  testWidgets('leaving a story after 30 s with 🏠 does not use up a story', (tester) async {
    final env = await pumpGrid(tester);
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    await tester.pump(const Duration(seconds: 30));
    expect(env.run.session.currentPlayed, greaterThanOrEqualTo(const Duration(seconds: 29)));
    await tester.tap(_home);
    await settle(tester);
    expect(find.byType(StoryGridScreen), findsOneWidget);
    expect(find.byType(StoryPlayerScreen), findsNothing);
    expect(env.run.session.listened, 0);
    expect(env.run.session.current, isNull);
    expect(env.remaining, 'Còn 2 truyện');
    expect(env.said(_pick), 2);
  });

  testWidgets('the back gesture in the player is 🏠: back to the grid, the session goes on', (tester) async {
    final env = await pumpGrid(tester);
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(StoryGridScreen), findsOneWidget);
    expect(env.run.session.current, isNull);
    expect(env.remaining, 'Còn 2 truyện');
  });

  testWidgets('a story that fails: Elsa says so, it leaves the grid and no story is used up', (tester) async {
    final env = await pumpGrid(tester);
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.error);
    expect(env.tts.texts.last, _error);
    await settle(tester);
    expect(find.byType(StoryGridScreen), findsOneWidget);
    expect(find.byType(StoryPlayerScreen), findsNothing);
    expect(_card('aaaaaaaaaaa'), findsNothing);
    expect(_card('bbbbbbbbbbb'), findsOneWidget);
    expect(env.run.failedThisRun, {'yt:aaaaaaaaaaa'});
    expect(env.remaining, 'Còn 2 truyện');
    expect(env.said(_pick), 1, reason: 'the error phrase already asks for another story');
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

  testWidgets('a double tap on a card opens one story', (tester) async {
    final env = await pumpGrid(tester);
    // Two taps before the player route is up (a real second tap could land during the push).
    final card = tester.widget<GestureDetector>(_card('aaaaaaaaaaa'));
    card.onTap!();
    card.onTap!();
    await settle(tester);
    expect(env.players.players, hasLength(1));
    expect(find.byType(StoryPlayerScreen), findsOneWidget);
  });

  testWidgets('time 10 min + stop now: at the limit the sound fades to 0, then good night', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
    expect(env.remaining, 'Còn 10 phút');
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    await tester.pump(const Duration(minutes: 10));
    expect(env.player.pauses, 0, reason: 'still fading');
    await tester.pump(const Duration(seconds: 6));
    expect(env.player.volumes, [100, 90, 80, 70, 60, 50, 40, 30, 20, 10, 0]);
    expect(env.player.pauses, 1);
    await settle(tester);
    expect(find.byType(StoryPlayerScreen), findsNothing);
    await expectEndThenHome(tester, env, _bye);
  });

  testWidgets('time + finish: the story playing at the limit plays on, then good night when it ends', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    await tester.pump(const Duration(minutes: 11));
    expect(find.byType(StoryPlayerScreen), findsOneWidget);
    expect(env.player.volumes, [100]);
    expect(env.player.pauses, 0);
    await emit(tester, env, StoryPlayerState.ended);
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  testWidgets('time + finish: a story is cut 10 minutes past the limit', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
    await openStory(tester, env, 'ccccccccccc'); // length unknown
    await emit(tester, env, StoryPlayerState.playing);
    await tester.pump(const Duration(minutes: 20));
    await tester.pump(const Duration(seconds: 6));
    expect(env.player.volumes.last, 0);
    expect(env.player.pauses, 1);
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  testWidgets('time runs out while on the grid: good night', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
    await tester.pump(const Duration(seconds: 30));
    expect(env.remaining, 'Còn 10 phút', reason: 'minutes round up');
    await tester.pump(const Duration(seconds: 40));
    expect(env.remaining, 'Còn 9 phút');
    await tester.pump(const Duration(minutes: 10));
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  testWidgets('backgroundPlay off: in the background the video pauses and the clock stops; back in front it waits for ▶', (tester) async {
    final env = await pumpGrid(
      tester,
      setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish), backgroundPlay: false),
    );
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    final before = env.run.session.elapsed;
    // The engine reports every step on the way out and back in.
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump(const Duration(minutes: 5));
    expect(env.player.pauses, 1);
    expect(env.run.isPlaying, isFalse);
    expect(env.run.session.elapsed, before);
    expect(env.player.backgroundPlay, isFalse);
    expect(env.bg.starts, isEmpty, reason: 'no foreground service without backgroundPlay');
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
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

  testWidgets('the snow holds still while the video plays and falls again after', (tester) async {
    final env = await pumpGrid(tester);
    await openStory(tester, env, 'aaaaaaaaaaa');
    final paused = ProviderScope.containerOf(tester.element(find.byType(StoryPlayerScreen))).read(snowfallPausedProvider);
    expect(paused.value, isFalse, reason: 'still loading');
    await emit(tester, env, StoryPlayerState.playing);
    expect(paused.value, isTrue);
    await emit(tester, env, StoryPlayerState.paused);
    expect(paused.value, isFalse);
    await emit(tester, env, StoryPlayerState.playing);
    expect(paused.value, isTrue);
    await tester.tap(_home);
    await settle(tester);
    expect(find.byType(StoryPlayerScreen), findsNothing);
    expect(paused.value, isFalse);

    // A story that ends by itself lets the snow go too.
    await openStory(tester, env, 'bbbbbbbbbbb');
    await emit(tester, env, StoryPlayerState.playing);
    expect(paused.value, isTrue);
    await emit(tester, env, StoryPlayerState.ended);
    expect(paused.value, isFalse);
  });

  testWidgets('listen mode covers the video with Elsa and the title; watch mode shows it', (tester) async {
    final env = await pumpGrid(tester);
    await openStory(tester, env, 'aaaaaaaaaaa');
    expect(find.byKey(const Key('story-listen-cover')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('story-listen-cover')), matching: find.text('Tấm Cám')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await pumpGrid(tester, setup: const StorySetup(mode: StoryViewMode.watch));
    await tester.tap(_card('aaaaaaaaaaa'));
    await settle(tester);
    expect(find.byKey(const Key('story-listen-cover')), findsNothing);
    expect(find.byKey(const Key('fake-story-video')), findsOneWidget);
  });

  testWidgets('taps on the video do nothing', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(mode: StoryViewMode.watch));
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    final video = find.byKey(const Key('fake-story-video'));
    expect(video.hitTestable(), findsNothing);
    await tester.tapAt(tester.getCenter(video));
    await tester.pump();
    expect(find.byType(StoryPlayerScreen), findsOneWidget);
    expect(env.player.pauses, 0);
  });

  testWidgets('picking the next story during the pop animation keeps the screen awake', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    await emit(tester, env, StoryPlayerState.ended);
    // The old player route is still animating out (and not yet disposed).
    tester.widget<GestureDetector>(_card('bbbbbbbbbbb')).onTap!();
    await settle(tester);
    expect(env.players.players, hasLength(2));
    expect(env.players.players.first.disposed, isTrue);
    expect(find.byType(StoryPlayerScreen), findsOneWidget);
    expect(env.awake.on, isTrue);
  });

  testWidgets('🏠 in the player pauses the video before going back', (tester) async {
    final env = await pumpGrid(tester);
    await openStory(tester, env, 'aaaaaaaaaaa');
    await emit(tester, env, StoryPlayerState.playing);
    await tester.tap(_home);
    expect(env.player.pauses, 1);
    await settle(tester);
    expect(env.awake.on, isFalse);
  });

  group('progress bar', () {
    final progress = find.byKey(const Key('story-progress'));

    double value(WidgetTester tester) => tester.widget<LinearProgressIndicator>(progress).value!;

    for (final mode in StoryViewMode.values) {
      testWidgets('shows position / duration in ${mode.name} mode and takes no touches', (tester) async {
        final env = await pumpGrid(tester, setup: StorySetup(mode: mode));
        await openStory(tester, env, 'aaaaaaaaaaa');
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

    testWidgets('hidden while the length is unknown', (tester) async {
      final env = await pumpGrid(tester);
      await openStory(tester, env, 'ccccccccccc');
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump();
      await emitPosition(tester, env, const Duration(minutes: 1));
      expect(progress, findsNothing);
    });
  });

  group('time + finish, paused after the limit', () {
    const setup = StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish));

    testWidgets('paused for 30 s after the limit: the story ends and good night', (tester) async {
      final env = await pumpGrid(tester, setup: setup);
      await openStory(tester, env, 'aaaaaaaaaaa');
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
      await openStory(tester, env, 'aaaaaaaaaaa');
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
      await openStory(tester, env, 'aaaaaaaaaaa');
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
      await openStory(tester, env, 'ccccccccccc');
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 19, seconds: 50));
      await tester.tap(_playPause);
      await tester.pump(const Duration(seconds: 15));
      await settle(tester);
      expect(find.byType(StoryEndScreen), findsOneWidget, reason: 'cut at the cap after only ~10 s paused');
      await expectEndThenHome(tester, env, _bye);
    });
  });

  testWidgets('backgroundPlay off: a video that starts playing while the app is hidden is paused again', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(backgroundPlay: false));
    await openStory(tester, env, 'aaaaaaaaaaa');
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(env.player.pauses, 1);
    await emit(tester, env, StoryPlayerState.playing);
    expect(env.player.pauses, 2);
    expect(env.run.isPlaying, isFalse);
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(env.player.plays, 0);
  });

  testWidgets('fits a 360x640 phone: grid, player (both modes) and end screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var env = await pumpGrid(tester);
    expect(tester.takeException(), isNull);
    for (final s in _stories) {
      final r = tester.getRect(_card(s.videoId));
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(360));
    }
    expect(tester.getRect(_remaining).right, lessThanOrEqualTo(360));
    await openStory(tester, env, 'ccccccccccc');
    expect(tester.takeException(), isNull);
    expect(tester.getRect(_playPause).bottom, lessThanOrEqualTo(640));
    expect(tester.getRect(_home).bottom, lessThanOrEqualTo(640));
    await tester.pumpWidget(const SizedBox());

    env = await pumpGrid(tester, setup: const StorySetup(mode: StoryViewMode.watch));
    await openStory(tester, env, 'ddddddddddd');
    expect(tester.takeException(), isNull);
    expect(tester.getRect(_playPause).bottom, lessThanOrEqualTo(640));
    await tester.tap(_home);
    await settle(tester);
    await tester.tap(_gridHome);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(StoryEndScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
  });

  group('away from the app', () {
    testWidgets('on the grid, away 10 minutes: the sitting ends while away; back in front good night and home', (tester) async {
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

    testWidgets('on the grid, away 5 minutes: the sitting goes on', (tester) async {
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

    testWidgets('in a story, away 20 minutes: back in front the story stops and good night', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      final env = await pumpGrid(tester, setup: const StorySetup(backgroundPlay: false), now: () => now);
      await openStory(tester, env, 'aaaaaaaaaaa');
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

    testWidgets('a story that fails while the app is away: Elsa does not say so; good night once back', (tester) async {
      final env = await pumpGrid(tester, stories: [_stories.first]);
      await openStory(tester, env, 'aaaaaaaaaaa');
      goAway(tester);
      await tester.pump();
      await emit(tester, env, StoryPlayerState.error);
      await tester.pump(const Duration(seconds: 6));
      expect(env.said(_error), 0);
      expect(env.run.failedThisRun, {'yt:aaaaaaaaaaa'});
      expect(env.awake.on, isFalse);
      comeBack(tester);
      await settle(tester);
      // Nothing left to pick: the end screen comes up once the app is in front again.
      await expectEndThenHome(tester, env, _bye);
      expect(env.said(_error), 0);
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

    testWidgets('a story that ends while the app is away: back on the grid Elsa does not ask for another', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await openStory(tester, env, 'aaaaaaaaaaa');
      goAway(tester);
      await tester.pump();
      await emit(tester, env, StoryPlayerState.ended);
      await settle(tester);
      expect(env.run.session.listened, 1);
      expect(env.said(_pick), 1, reason: 'only the first one, before the story');
      comeBack(tester);
      await settle(tester);
      expect(find.byType(StoryGridScreen), findsOneWidget);
      expect(find.byType(StoryEndScreen), findsNothing);
    });
  });

  group('background play (screen off)', () {
    testWidgets('the story plays on in the background, the service runs and the clock goes on', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 30), StoryOverrun.finish)));
      expect(env.run.setup.backgroundPlay, isTrue, reason: 'listen only: on by default');
      await openStory(tester, env, 'aaaaaaaaaaa');
      expect(env.player.backgroundPlay, isTrue);
      expect(env.bg.starts, ['Tấm Cám'], reason: 'started while the app is still in front');
      await emit(tester, env, StoryPlayerState.playing);
      final before = env.run.session.elapsed;
      goAway(tester);
      await tester.pump(const Duration(minutes: 1));
      expect(env.player.pauses, 0);
      expect(env.run.isPlaying, isTrue);
      expect(env.bg.running, isTrue);
      expect(env.run.session.elapsed - before, const Duration(minutes: 1));
      expect(env.run.session.currentPlayed, greaterThanOrEqualTo(const Duration(minutes: 1)));
      comeBack(tester);
      await tester.pump();
      expect(env.player.plays, 0, reason: 'never paused, so nothing to resume');
      expect(env.bg.running, isTrue);
      expect(find.text('⏸️'), findsOneWidget);

      // Paused in front: the service stops; ▶ starts it again; 🏠 stops it.
      await tester.tap(_playPause);
      await tester.pump();
      await tester.pump();
      expect(env.bg.running, isFalse);
      await tester.tap(_playPause);
      await tester.pump();
      await tester.pump();
      expect(env.bg.running, isTrue);
      expect(env.bg.starts, hasLength(2));
      await tester.tap(_home);
      await settle(tester);
      expect(env.bg.running, isFalse);
      expect(find.byType(StoryGridScreen), findsOneWidget);
    });

    testWidgets('time + stop now runs out in the background: fade, stop, service off; good night once back', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      await openStory(tester, env, 'aaaaaaaaaaa');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(minutes: 10));
      expect(env.bg.running, isTrue, reason: 'still on during the fade');
      await tester.pump(const Duration(seconds: 6));
      expect(env.player.volumes, [100, 90, 80, 70, 60, 50, 40, 30, 20, 10, 0]);
      expect(env.player.pauses, 1);
      expect(env.bg.running, isFalse);
      expect(env.run.isPlaying, isFalse);
      expect(env.run.session.current, isNull);
      expect(env.run.shouldEnd, isTrue);
      expect(env.awake.on, isFalse);
      expect(env.said(_bye), 0, reason: 'Elsa says nothing in the background');
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
      expect(env.bg.running, isFalse);
    });

    testWidgets('count limit: the last story ends in the background → service off; good night once back', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(1)));
      await openStory(tester, env, 'aaaaaaaaaaa');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(minutes: 2));
      await emit(tester, env, StoryPlayerState.ended);
      await tester.pump(const Duration(seconds: 1));
      expect(env.bg.running, isFalse);
      expect(env.run.session.listened, 1);
      expect(env.run.shouldEnd, isTrue);
      expect(env.players.players, hasLength(1), reason: 'no next story');
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('a story that ends in the background with stories left: back to the grid, nothing new plays', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await openStory(tester, env, 'aaaaaaaaaaa');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(seconds: 30));
      await emit(tester, env, StoryPlayerState.ended);
      await tester.pump(const Duration(minutes: 1));
      expect(env.bg.running, isFalse);
      expect(env.players.players, hasLength(1));
      expect(env.run.isPlaying, isFalse);
      comeBack(tester);
      await settle(tester);
      expect(find.byType(StoryGridScreen), findsOneWidget);
      expect(find.byType(StoryPlayerScreen), findsNothing);
      expect(find.byType(StoryEndScreen), findsNothing);
      expect(env.said(_pick), 1, reason: 'Elsa did not ask while away');
      expect(env.remaining, 'Còn 2 truyện');
    });

    testWidgets('paused in the background: service off, and 10 minutes later the sitting has expired', (tester) async {
      var now = DateTime(2026, 11, 3, 20);
      final env = await pumpGrid(tester, now: () => now);
      await openStory(tester, env, 'aaaaaaaaaaa');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      now = now.add(const Duration(minutes: 30));
      await tester.pump(const Duration(seconds: 5));
      await emit(tester, env, StoryPlayerState.paused);
      expect(env.bg.running, isFalse);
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
      await openStory(tester, env, 'ccccccccccc');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      now = now.add(const Duration(minutes: 25));
      await tester.pump(const Duration(seconds: 5));
      comeBack(tester);
      await settle(tester);
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      expect(env.run.expired, isFalse);
      expect(env.bg.running, isTrue);
    });

    testWidgets('a video that finishes loading in the background plays on', (tester) async {
      final env = await pumpGrid(tester);
      await openStory(tester, env, 'aaaaaaaaaaa');
      goAway(tester);
      await tester.pump();
      await emit(tester, env, StoryPlayerState.playing);
      expect(env.player.pauses, 0);
      expect(env.run.isPlaying, isTrue);
      expect(env.bg.running, isTrue);
    });

    testWidgets('a story that fails stops the service', (tester) async {
      final env = await pumpGrid(tester);
      await openStory(tester, env, 'aaaaaaaaaaa');
      expect(env.bg.running, isTrue);
      await emit(tester, env, StoryPlayerState.error);
      expect(env.bg.running, isFalse);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
    });

    testWidgets('stuck buffering in the background: the clock goes on; after 2 minutes pause + service off; 10 minutes later the sitting ends', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await openStory(tester, env, 'ccccccccccc');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(seconds: 10));
      await emit(tester, env, StoryPlayerState.loading);
      final before = env.run.session.elapsed;
      await tester.pump(const Duration(minutes: 1));
      expect(env.run.session.elapsed - before, greaterThanOrEqualTo(const Duration(seconds: 59)), reason: 'buffering counts');
      expect(env.bg.running, isTrue);
      expect(env.player.pauses, 0);
      await tester.pump(const Duration(seconds: 62));
      expect(env.player.pauses, 1, reason: 'stuck for 2 minutes: paused');
      expect(env.bg.running, isFalse);
      expect(env.run.isLoading, isFalse);
      final stalledAt = env.run.session.elapsed;
      await tester.pump(const Duration(minutes: 9));
      expect(env.run.session.elapsed, stalledAt, reason: 'the clock stands once stalled');
      expect(find.byType(StoryPlayerScreen), findsOneWidget);
      await tester.pump(const Duration(minutes: 1, seconds: 2));
      expect(env.run.expired, isTrue, reason: 'expired from the timer while still away');
      expect(env.run.session.current, isNull, reason: 'the story was stopped');
      expect(env.bg.running, isFalse);
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('stalled in the background, back in front ▶ tries again and the service runs again', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(3)));
      await openStory(tester, env, 'ccccccccccc');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await emit(tester, env, StoryPlayerState.loading);
      await tester.pump(const Duration(minutes: 2, seconds: 2));
      expect(env.bg.running, isFalse);
      comeBack(tester);
      await settle(tester);
      expect(find.text('▶️'), findsOneWidget);
      await tester.tap(_playPause);
      await tester.pump();
      await tester.pump();
      expect(env.player.plays, 1);
      expect(env.bg.running, isTrue);
      expect(env.run.isPlaying, isTrue);
    });

    testWidgets('time + stop now still cuts a story that is buffering in the background', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
      await openStory(tester, env, 'aaaaaaaaaaa');
      await emit(tester, env, StoryPlayerState.playing);
      await tester.pump(const Duration(minutes: 9, seconds: 30));
      goAway(tester);
      await emit(tester, env, StoryPlayerState.loading);
      await tester.pump(const Duration(seconds: 40));
      expect(env.player.pauses, 1);
      expect(env.player.volumes, [100], reason: 'nothing playing to fade');
      expect(env.bg.running, isFalse);
      expect(env.run.session.current, isNull);
      comeBack(tester);
      await settle(tester);
      await expectEndThenHome(tester, env, _bye);
    });

    testWidgets('video mode: off by default, so the video pauses in the background and no service runs', (tester) async {
      final env = await pumpGrid(tester, setup: const StorySetup(mode: StoryViewMode.watch));
      await openStory(tester, env, 'aaaaaaaaaaa');
      await emit(tester, env, StoryPlayerState.playing);
      goAway(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(env.player.pauses, 1);
      expect(env.bg.starts, isEmpty);
      expect(env.bg.stops, 0);
    });
  });

  testWidgets('time + stop now while the video is still loading: it is paused anyway', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
    await openStory(tester, env, 'aaaaaaaaaaa');
    await tester.pump(const Duration(minutes: 10));
    expect(env.player.pauses, 1);
    expect(env.player.volumes, [100], reason: 'nothing to fade');
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });

  testWidgets('count mode: a story still playing after 60 minutes is cut, then good night', (tester) async {
    final env = await pumpGrid(tester, setup: const StorySetup(limit: CountLimit(5)));
    await openStory(tester, env, 'ccccccccccc');
    await emit(tester, env, StoryPlayerState.playing);
    await tester.pump(const Duration(minutes: 60));
    await tester.pump(const Duration(seconds: 6));
    expect(env.player.pauses, 1);
    await settle(tester);
    await expectEndThenHome(tester, env, _bye);
  });
}
