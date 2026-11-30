import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:xoai_castle/features/story/page_visibility_override.dart';
import 'package:xoai_castle/features/story/youtube_story_player.dart';

/// Records what the story player asks of the WebView; [ready] plays the player
/// page's `Ready` message.
class _FakeWebView extends PlatformWebViewController {
  _FakeWebView(super.params) : super.implementation();

  final scripts = <String>[];
  final html = <String>[];
  JavaScriptChannelParams? channel;

  void ready() => channel!.onMessageReceived(
    JavaScriptMessage(message: jsonEncode({'Ready': <String, Object>{}, 'playerId': channel!.name})),
  );

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async => this.html.add(html);

  @override
  Future<void> runJavaScript(String javaScript) async => scripts.add(javaScript);

  @override
  Future<Object> runJavaScriptReturningResult(String javaScript) async => '';

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async => channel = params;

  @override
  Future<void> removeJavaScriptChannel(String javaScriptChannelName) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async {}

  @override
  Future<void> setUserAgent(String? userAgent) async {}

  @override
  Future<void> enableZoom(bool enabled) async {}

  @override
  Future<void> setBackgroundColor(Color color) async {}
}

class _FakeNavigationDelegate extends PlatformNavigationDelegate {
  _FakeNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback onNavigationRequest) async {}

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {}

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {}

  @override
  Future<void> setOnProgress(ProgressCallback onProgress) async {}

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback onWebResourceError) async {}

  @override
  Future<void> setOnUrlChange(UrlChangeCallback onUrlChange) async {}

  @override
  Future<void> setOnHttpAuthRequest(HttpAuthRequestCallback onHttpAuthRequest) async {}

  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback onHttpError) async {}

  @override
  Future<void> setOnSSlAuthError(SslAuthErrorCallback onSslAuthError) async {}
}

class _FakeWebViewPlatform extends WebViewPlatform {
  final views = <_FakeWebView>[];

  @override
  PlatformWebViewController createPlatformWebViewController(PlatformWebViewControllerCreationParams params) {
    final v = _FakeWebView(params);
    views.add(v);
    return v;
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(PlatformNavigationDelegateCreationParams params) =>
      _FakeNavigationDelegate(params);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeWebViewPlatform platform;

  setUp(() => WebViewPlatform.instance = platform = _FakeWebViewPlatform());

  int overrides(_FakeWebView v) => v.scripts.where((s) => s == pageVisibilityOverrideJs).length;

  Future<void> loadVideo({required bool backgroundPlay}) async {
    final player = YoutubeStoryPlayer(controls: false, backgroundPlay: backgroundPlay);
    final view = platform.views.single;
    final load = player.load('aaaaaaaaaaa');
    await pumpEventQueue();
    expect(view.html, hasLength(1), reason: 'the player page is loaded');
    view.ready();
    await load;
    expect(view.scripts.where((s) => s.startsWith('player.loadVideoById(')), hasLength(1));
    if (backgroundPlay) {
      expect(overrides(view), 2, reason: 'after the page load and again once the player (and its iframe) is ready');
      final loadAt = view.scripts.indexWhere((s) => s.startsWith('player.loadVideoById('));
      expect(view.scripts.lastIndexOf(pageVisibilityOverrideJs), greaterThan(loadAt));
    } else {
      expect(overrides(view), 0);
    }
    player.dispose();
  }

  test('with backgroundPlay the visibility override is run in the player page', () => loadVideo(backgroundPlay: true));

  test('without backgroundPlay the page is left alone', () => loadVideo(backgroundPlay: false));

  test('the override makes the page and the YouTube iframe look visible and swallows hide events', () {
    const js = pageVisibilityOverrideJs;
    for (final part in [
      "hidden: false",
      "webkitHidden: false",
      "visibilityState: 'visible'",
      "webkitVisibilityState: 'visible'",
      'd.hasFocus = function () { return true; }',
      "'visibilitychange', 'webkitvisibilitychange', 'pagehide', 'blur'",
      'stopImmediatePropagation',
      'addEventListener(t, stop, true)',
      'contentWindow',
      "addEventListener('load'",
      'MutationObserver',
    ]) {
      expect(js, contains(part));
    }
  });

  test('the "already patched" mark is on the document, so a reused window with a new document is patched again', () {
    const js = pageVisibilityOverrideJs;
    expect(js, contains('if (!d || d.__xoaiAlwaysVisible) return;'));
    expect(js, contains('d.__xoaiAlwaysVisible = true;'));
    expect(js, isNot(contains('w.__xoaiAlwaysVisible')));
    expect(js, contains('w.__xoaiStopHide || (w.__xoaiStopHide = function'), reason: 'one listener per window, no doubles');
  });
}
