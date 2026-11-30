import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xoai_castle/features/story/story_library.dart';
import 'package:xoai_castle/features/story/story_models.dart';
import 'package:xoai_castle/features/story/story_run.dart';

Story story(String id, {int? min, StoryTopic topic = StoryTopic.fairyVi}) => Story(
  videoId: id.padRight(11, 'x'),
  title: 'Truyện $id',
  topic: topic,
  duration: min == null ? null : Duration(minutes: min),
);

/// A stopwatch the test moves by hand (e.g. to play a timer that fired late).
class FakeStopwatch implements Stopwatch {
  @override
  Duration elapsed = Duration.zero;

  @override
  void start() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

StoryLibrary library(List<Story> stories, {Set<String> hidden = const {}}) =>
    StoryLibrary(bundled: stories, user: const [], hidden: hidden);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.resumed));

  StoryRun newRun({
    StorySetup setup = const StorySetup(),
    List<Story>? stories,
    DateTime Function()? now,
    Stopwatch? stopwatch,
  }) => StoryRun(setup: setup, library: library(stories ?? [story('a'), story('b')]), now: now, stopwatch: stopwatch);

  group('clock', () {
    test('ticks once a second while the app is in the foreground and notifies each tick', () {
      fakeAsync((async) {
        final run = newRun();
        var notified = 0;
        run.addListener(() => notified++);
        async.elapse(const Duration(seconds: 5));
        expect(run.session.elapsed, const Duration(seconds: 5));
        expect(notified, 5);
        run.dispose();
      });
    });

    test('stops while the app is in the background (paused or hidden) and goes on when resumed', () {
      fakeAsync((async) {
        final run = newRun();
        async.elapse(const Duration(seconds: 3));
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        async.elapse(const Duration(seconds: 30));
        expect(run.session.elapsed, const Duration(seconds: 3));
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        async.elapse(const Duration(seconds: 30));
        expect(run.session.elapsed, const Duration(seconds: 3));
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        async.elapse(const Duration(seconds: 2));
        expect(run.session.elapsed, const Duration(seconds: 5));
        run.dispose();
      });
    });

    test('keeps ticking while only inactive (e.g. the notification shade is down)', () {
      fakeAsync((async) {
        final run = newRun();
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        async.elapse(const Duration(seconds: 4));
        expect(run.session.elapsed, const Duration(seconds: 4));
        run.dispose();
      });
    });

    test('story time only grows while isPlaying', () {
      fakeAsync((async) {
        final run = newRun();
        run.session.startStory(story('a'));
        async.elapse(const Duration(seconds: 10));
        expect(run.session.currentPlayed, Duration.zero);
        run.isPlaying = true;
        async.elapse(const Duration(seconds: 7));
        expect(run.session.currentPlayed, const Duration(seconds: 7));
        expect(run.session.elapsed, const Duration(seconds: 17));
        run.dispose();
      });
    });

    test('advances by the real time elapsed, not by the number of ticks (a late timer loses nothing)', () {
      fakeAsync((async) {
        final watch = FakeStopwatch();
        final run = newRun(stopwatch: watch);
        run.session.startStory(story('a'));
        run.isPlaying = true;
        watch.elapsed = const Duration(seconds: 1);
        async.elapse(StoryRun.tick);
        expect(run.session.elapsed, const Duration(seconds: 1));
        watch.elapsed = const Duration(seconds: 7);
        async.elapse(StoryRun.tick);
        expect(run.session.elapsed, const Duration(seconds: 7));
        expect(run.session.currentPlayed, const Duration(seconds: 7));
        run.dispose();
      });
    });

    test('time while the clock stood still is not counted when it starts again', () {
      fakeAsync((async) {
        final watch = FakeStopwatch();
        final run = newRun(setup: const StorySetup(backgroundPlay: false), stopwatch: watch);
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        // Frozen in the background: no tick ran at all.
        watch.elapsed = const Duration(minutes: 5);
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        watch.elapsed += const Duration(seconds: 1);
        async.elapse(StoryRun.tick);
        expect(run.session.elapsed, const Duration(seconds: 1));
        run.dispose();
      });
    });

    test('dispose stops the clock and the lifecycle observer', () {
      fakeAsync((async) {
        final run = newRun();
        async.elapse(const Duration(seconds: 2));
        run.dispose();
        async.elapse(const Duration(seconds: 10));
        WidgetsBinding.instance.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        expect(run.session.elapsed, const Duration(seconds: 2));
        expect(async.periodicTimerCount, 0);
      });
    });
  });

  group('background expiry', () {
    void away(Duration d, void Function(Duration) advanceClock) {
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
      }
      advanceClock(d);
      for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
      }
    }

    test('away 10 minutes or more: the sitting has expired and should end', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      var notified = 0;
      run.addListener(() => notified++);
      expect(storyBackgroundExpiry, const Duration(minutes: 10));
      away(const Duration(minutes: 10), (d) => now = now.add(d));
      expect(run.expired, isTrue);
      expect(run.shouldEnd, isTrue);
      expect(notified, greaterThan(0), reason: 'screens hear about it at once');
      run.dispose();
    });

    test('away 5 minutes: the sitting goes on', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      away(const Duration(minutes: 5), (d) => now = now.add(d));
      expect(run.expired, isFalse);
      expect(run.shouldEnd, isFalse);
      run.dispose();
    });

    test('short trips away do not add up', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      for (var i = 0; i < 3; i++) {
        away(const Duration(minutes: 6), (d) => now = now.add(d));
      }
      expect(run.expired, isFalse);
      run.dispose();
    });

    test('expired with a story playing: shouldEnd waits for the player to end it', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      run.session.startStory(story('a'));
      away(const Duration(minutes: 20), (d) => now = now.add(d));
      expect(run.expired, isTrue);
      expect(run.shouldEnd, isFalse);
      run.session.finishStory(completed: false);
      expect(run.shouldEnd, isTrue);
      run.dispose();
    });
  });

  group('background play', () {
    void goAway() {
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
      }
    }

    void comeBack() {
      for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
      }
    }

    test('with backgroundPlay the clock goes on in the background while a story plays', () {
      fakeAsync((async) {
        final run = newRun(setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.stopNow)));
        run.session.startStory(story('a'));
        run.isPlaying = true;
        var notified = 0;
        run.addListener(() => notified++);
        goAway();
        async.elapse(const Duration(seconds: 30));
        expect(run.session.elapsed, const Duration(seconds: 30));
        expect(run.session.currentPlayed, const Duration(seconds: 30));
        expect(notified, 30, reason: 'screens still hear every tick (no frames needed)');
        run.isPlaying = false;
        async.elapse(const Duration(seconds: 30));
        expect(run.session.elapsed, const Duration(seconds: 30), reason: 'paused in the background: the clock stands');
        run.dispose();
      });
    });

    test('without backgroundPlay the clock stands in the background even if isPlaying', () {
      fakeAsync((async) {
        final run = newRun(setup: const StorySetup(mode: StoryViewMode.watch));
        expect(run.setup.backgroundPlay, isFalse);
        run.isPlaying = true;
        goAway();
        async.elapse(const Duration(seconds: 30));
        expect(run.session.elapsed, Duration.zero);
        run.dispose();
      });
    });

    test('the 10-minute expiry does not count time spent playing in the background', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      run.session.startStory(story('a'));
      run.isPlaying = true;
      goAway();
      now = now.add(const Duration(minutes: 30));
      comeBack();
      expect(run.expired, isFalse);
      run.dispose();
    });

    test('the expiry counts from when background playback stopped', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      run.session.startStory(story('a'));
      run.isPlaying = true;
      goAway();
      now = now.add(const Duration(minutes: 30));
      run.isPlaying = false;
      now = now.add(const Duration(minutes: 9));
      comeBack();
      expect(run.expired, isFalse);

      run.isPlaying = true;
      goAway();
      now = now.add(const Duration(minutes: 5));
      run.isPlaying = false;
      now = now.add(const Duration(minutes: 10));
      comeBack();
      expect(run.expired, isTrue);
      run.dispose();
    });

    test('playing again in the background forgives the pause so far', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(now: () => now);
      goAway();
      now = now.add(const Duration(minutes: 8));
      run.isPlaying = true;
      now = now.add(const Duration(minutes: 8));
      run.isPlaying = false;
      now = now.add(const Duration(minutes: 8));
      comeBack();
      expect(run.expired, isFalse);
      run.dispose();
    });

    test('loading/buffering in the background counts like playing for the limits, but not as story time', () {
      fakeAsync((async) {
        final run = newRun();
        run.session.startStory(story('a'));
        run.isLoading = true;
        goAway();
        async.elapse(const Duration(seconds: 30));
        expect(run.session.elapsed, const Duration(seconds: 30));
        expect(run.session.currentPlayed, Duration.zero);
        expect(run.loadingInBackground, const Duration(seconds: 30));
        run.isLoading = false;
        run.isPlaying = true;
        expect(run.loadingInBackground, Duration.zero);
        async.elapse(const Duration(seconds: 5));
        expect(run.session.currentPlayed, const Duration(seconds: 5));
        run.isPlaying = false;
        run.isLoading = true;
        async.elapse(const Duration(seconds: 3));
        expect(run.loadingInBackground, const Duration(seconds: 3));
        comeBack();
        expect(run.loadingInBackground, Duration.zero, reason: 'only counts in the background');
        run.dispose();
      });
    });

    test('in the background the expiry fires from the timer, without waiting for the app to come back', () {
      fakeAsync((async) {
        var now = DateTime(2026, 11, 3, 20);
        final run = newRun(now: () => now);
        var notified = 0;
        run.addListener(() => notified++);
        goAway();
        now = now.add(const Duration(minutes: 9, seconds: 59));
        async.elapse(StoryRun.tick);
        expect(run.expired, isFalse);
        now = now.add(const Duration(seconds: 1));
        async.elapse(StoryRun.tick);
        expect(run.expired, isTrue);
        expect(notified, 1);
        async.elapse(const Duration(minutes: 1));
        expect(notified, 1, reason: 'said once');
        run.dispose();
      });
    });

    test('playing on in the background never expires from the timer', () {
      fakeAsync((async) {
        var now = DateTime(2026, 11, 3, 20);
        final run = newRun(now: () => now);
        run.isPlaying = true;
        goAway();
        now = now.add(const Duration(minutes: 30));
        async.elapse(const Duration(seconds: 5));
        expect(run.expired, isFalse);
        run.dispose();
      });
    });

    test('without backgroundPlay a story playing does not stop the expiry', () {
      var now = DateTime(2026, 11, 3, 20);
      final run = newRun(setup: const StorySetup(backgroundPlay: false), now: () => now);
      run.isPlaying = true;
      goAway();
      now = now.add(const Duration(minutes: 10));
      comeBack();
      expect(run.expired, isTrue);
      run.dispose();
    });
  });

  group('pickable', () {
    test('visible stories of the chosen topics', () {
      final run = StoryRun(
        setup: const StorySetup(topics: {StoryTopic.princess}),
        library: library([
          story('a'),
          story('b', topic: StoryTopic.princess),
          story('c', topic: StoryTopic.princess),
        ], hidden: {story('c').id}),
      );
      expect(run.pickable.map((s) => s.title), ['Truyện b']);
      run.dispose();
    });

    test('all topics when none chosen; stories that failed this run are left out', () {
      final run = newRun(stories: [story('a'), story('b'), story('c')]);
      expect(run.pickable, hasLength(3));
      run.failedThisRun.add(story('b').id);
      expect(run.pickable.map((s) => s.title), ['Truyện a', 'Truyện c']);
      run.dispose();
    });

    test('time + finish hides stories longer than the time left + 10 minutes', () {
      fakeAsync((async) {
        final run = newRun(
          setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)),
          stories: [story('short', min: 5), story('long', min: 19), story('unknown')],
        );
        expect(run.pickable, hasLength(3));
        async.elapse(const Duration(minutes: 2));
        expect(run.pickable.map((s) => s.title), ['Truyện short', 'Truyện unknown']);
        run.dispose();
      });
    });
  });

  group('shouldEnd', () {
    test('when the count limit is reached and no story is playing', () {
      final run = newRun(setup: const StorySetup(limit: CountLimit(1)));
      expect(run.shouldEnd, isFalse);
      run.session.startStory(story('a'));
      expect(run.shouldEnd, isFalse);
      run.session.finishStory(completed: true);
      expect(run.session.limitReached, isTrue);
      expect(run.shouldEnd, isTrue);
      run.dispose();
    });

    test('not while the last story is still playing past the time limit', () {
      fakeAsync((async) {
        final run = newRun(setup: const StorySetup(limit: TimeLimit(Duration(minutes: 10), StoryOverrun.finish)));
        run.session.startStory(story('a'));
        run.isPlaying = true;
        async.elapse(const Duration(minutes: 11));
        expect(run.session.limitReached, isTrue);
        expect(run.shouldEnd, isFalse);
        run.session.finishStory(completed: true);
        expect(run.shouldEnd, isTrue);
        run.dispose();
      });
    });

    test('when nothing is left to pick', () {
      final run = newRun(stories: [story('a')]);
      expect(run.shouldEnd, isFalse);
      run.failedThisRun.add(story('a').id);
      expect(run.shouldEnd, isTrue);
      run.dispose();
    });
  });
}
