/// JavaScript that makes the story player page look visible all the time, so
/// YouTube does not pause the video when the screen goes off or the app goes to
/// the background (the parent turned on "keep playing with the screen off").
///
/// Where it applies: youtube_player_iframe loads its own player.html with
/// `loadHtmlString(baseUrl: 'https://www.youtube-nocookie.com')`, and that page
/// builds `YT.Player` with the IFrame API, which puts the real player in an
/// `<iframe src="https://www.youtube-nocookie.com/embed/…">`. Both documents have
/// the same origin, so the top page may reach into the iframe
/// (`iframe.contentWindow`) — the package itself does that for its fullscreen
/// button. The script patches the top window and every iframe window it can
/// reach, again after each iframe (re)load and for iframes added later.
///
/// In each window: `document.hidden` → false, `visibilityState` → 'visible'
/// (and the webkit-prefixed ones), `hasFocus()` → true, and a capturing listener
/// on the window stops `visibilitychange` / `webkitvisibilitychange` /
/// `pagehide` / window `blur` before any listener on the document (the capture
/// on window runs first) or a later window listener sees them. Element events
/// (e.g. an input's blur) pass. Running it again is harmless: the "done" mark
/// is on the document, so a window reused for a new document is patched again.
const pageVisibilityOverrideJs = r'''
(function () {
  var types = ['visibilitychange', 'webkitvisibilitychange', 'pagehide', 'blur'];
  function patch(w) {
    try {
      if (!w) return;
      var d = w.document;
      // Keyed on the document: a window can be reused for a new document
      // (the iframe's about:blank → same-origin /embed/ page), which must be patched again.
      if (!d || d.__xoaiAlwaysVisible) return;
      var props = { hidden: false, webkitHidden: false, visibilityState: 'visible', webkitVisibilityState: 'visible' };
      Object.keys(props).forEach(function (k) {
        var v = props[k];
        Object.defineProperty(d, k, { configurable: true, get: function () { return v; } });
      });
      d.hasFocus = function () { return true; };
      // One listener function per window: re-adding it never doubles up, and it
      // is added again if the new document's window lost its listeners.
      var stop = w.__xoaiStopHide || (w.__xoaiStopHide = function (e) {
        var t = e.target;
        if (t && t.nodeType === 1) return;
        e.stopImmediatePropagation();
      });
      types.forEach(function (t) { w.addEventListener(t, stop, true); });
      d.__xoaiAlwaysVisible = true;
    } catch (e) {}
  }
  function patchFrames() {
    var frames = document.getElementsByTagName('iframe');
    for (var i = 0; i < frames.length; i++) {
      var f = frames[i];
      if (!f.__xoaiHooked) {
        f.__xoaiHooked = true;
        f.addEventListener('load', function () { patch(this.contentWindow); });
      }
      patch(f.contentWindow);
    }
  }
  patch(window);
  patchFrames();
  if (!window.__xoaiFrameObserver && window.MutationObserver) {
    window.__xoaiFrameObserver = new window.MutationObserver(patchFrames);
    window.__xoaiFrameObserver.observe(document.documentElement, { childList: true, subtree: true });
  }
})();
''';
