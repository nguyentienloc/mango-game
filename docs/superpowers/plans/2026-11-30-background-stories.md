# 🌙 Nghe truyện khi tắt màn hình + truyện mới — Design + Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development.

**Goal:** v1.1.0 — (1) truyện YouTube tiếp tục phát khi tắt màn hình / app chạy nền (người dùng chấp nhận việc vượt giới hạn phát nền của trình phát nhúng YouTube cho app gia đình); (2) thêm truyện "Cảnh sát trưởng Labrador" và kênh FairyTalesVietnamese với 2 chủ đề mới.

## Global Constraints
- Nhánh `feat/bg-stories`. Phát hành `1.1.0+13`, tag `v1.1.0`. Flutter 3.47.9 (CI đã ghim).
- `StorySetup` thêm `backgroundPlay` (bool): mặc định `true` khi chế độ 🌙 Chỉ nghe, `false` khi 🎬 Xem video (bố mẹ bật/tắt được); lưu cùng setup cũ (JSON thiếu trường → theo mặc định của chế độ). Màn cài đặt: `SwitchListTile` "🔒 Vẫn phát khi tắt màn hình" (`Key('story-background')`).
- Khi `backgroundPlay` bật và app vào nền / tắt màn hình trong lúc truyện ĐANG phát:
  - Không gọi `pause()`; video tiếp tục (tiếng). Trang trình phát được tiêm JS ghi đè Page Visibility (`document.hidden=false`, `visibilityState='visible'`, chặn sự kiện `visibilitychange`/`webkitvisibilitychange`/`pagehide`/`blur` tới trình phát) để YouTube không tự dừng; WebView không bị `onPause()`/`pauseTimers()` (kiểm tra plugin `webview_flutter_android` có tự gọi không; nếu có thì chặn trong chế độ này).
  - Android: một foreground service loại `mediaPlayback` (Kotlin trong `android/app/src/main/kotlin/...`, hoặc package nhỏ nếu hợp lý — ghi lý do) chạy suốt lúc phát nền, thông báo "Đang kể chuyện… 🌙 <tên truyện>" (kênh thông báo mức thấp, không âm thanh), giữ PARTIAL_WAKE_LOCK; dừng khi tạm dừng/hết truyện/kết thúc phiên/rời màn phát. Quyền: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `WAKE_LOCK`, `POST_NOTIFICATIONS` (xin lúc bấm Bắt đầu nếu backgroundPlay bật; từ chối vẫn phát được nếu Android cho phép, chỉ không có thông báo).
  - Đồng hồ phiên (`StoryRun`) TIẾP TỤC chạy khi ở nền mà truyện đang phát (dùng thời gian thực trôi qua, không dựa vào frame/Ticker vì ở nền không có frame — Timer.periodic vẫn chạy). Các giới hạn vẫn áp dụng ở nền: hết giờ (stopNow → nhỏ dần rồi dừng; finish → hết truyện/cap 10 phút), hết lượt (truyện hiện tại kết thúc tự nhiên ⇒ không phát truyện kế), 30 s tạm dừng sau hạn… Khi phiên kết thúc lúc ở nền: dừng video, dừng service, đánh dấu kết thúc; khi mở lại app → màn kết thúc (im lặng nếu vẫn ở nền) → về màn chính. Hết video lúc ở nền (truyện xong, còn lượt) → dừng tiếng, quay về lưới (không tự phát truyện khác).
  - Hết hạn nền 10 phút (v1.0) chỉ tính khi KHÔNG đang phát nền.
  - Elsa không nói khi app ở nền (giữ nguyên).
- `backgroundPlay` tắt → giữ hành vi cũ (tạm dừng khi vào nền).
- Tuyết rơi vẫn dừng khi ở nền / khi đang phát truyện.
- Truyện mới: `StoryTopic` thêm `labrador` "Cảnh sát trưởng Labrador" và `fairyWorld` (`fairy_world`) "Cổ tích thế giới"; validator chấp nhận; nối danh sách đã kiểm tra vào `content/packs/stories.json` (+ THIRD_PARTY_NOTICES). (Task 2, sau khi có danh sách.)
- Mọi màn vừa 360×640; `flutter analyze --no-fatal-infos` sạch; `flutter test` xanh; không `dart format` toàn repo.

### Task 1: Phát nền
Files: `lib/features/story/{story_models,story_run,story_player_screen,youtube_story_player,story_setup_screen}.dart`, `lib/core/...` (interface `BackgroundPlayback` start(title)/stop() + fake), Android manifest + Kotlin service + MethodChannel, tests.
Tests (fake player/lifecycle/clock): backgroundPlay bật → vào nền không pause, service start; hết giờ ở nền (stopNow) → fade + dừng + service stop + phiên kết thúc, mở lại → màn kết thúc → home; hết lượt ở nền; tạm dừng ở nền → service stop, 10 phút → hết hạn; backgroundPlay tắt → hành vi cũ; setup lưu/đọc trường mới & mặc định theo chế độ; JS ghi đè visibility được tiêm (kiểm tra chuỗi script/được gọi qua controller).
Commit `feat: keep stories playing with the screen off`.

### Task 2: Truyện mới (controller)
Topic enum + validator + stories.json + notices + tests. Commit `content: Sheriff Labrador and FairyTales stories`.

### Task 3 (controller): review → `1.1.0+13` → PR → CI → merge → tag → cài máy (khi điện thoại nối adb).
