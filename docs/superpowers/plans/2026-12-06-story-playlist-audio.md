# 🌙 Nghe truyện: giữ 3 s để mở, chọn danh sách trước, nghe khi tắt màn hình (âm thanh), màn tối — Plan

> REQUIRED SUB-SKILL: superpowers:subagent-driven-development. Task A và B chạy song song trong worktree riêng; controller gộp vào `feat/story-playlist`.

**Goal:** v1.2.0.
1. Bỏ cổng toán: nút 🌙 ở màn chính phải **bấm giữ 3 giây** mới mở (vòng tiến độ quanh nút như nút 🔒 khu bố mẹ; nhả sớm → không mở, không nói; chạm ngắn → Elsa nói "Bấm giữ để mở nha!" (phrase mới `story_hold_hint`, vi)). Xóa `MathGateScreen` + logic/test của nó.
2. **Chọn danh sách trước**: màn lưới cho chọn nhiều truyện (chạm thẻ → thêm vào hàng chờ, hiện huy hiệu số thứ tự 1,2,3…; chạm lại → bỏ, số tự đánh lại); nút lớn **▶ Phát** (`Key('story-play-queue')`, tắt khi chưa chọn). Giới hạn số truyện: không cho chọn quá N (thẻ còn lại mờ, chạm → rung nhẹ). Giới hạn thời gian: chọn tùy ý, truyện có độ dài > thời gian còn lại + 10 phút bị mờ như cũ (chế độ finish). Bấm ▶ → phát lần lượt cả danh sách KHÔNG quay về lưới giữa các truyện; hết danh sách / hết giới hạn → màn kết thúc như cũ. Truyện lỗi → bỏ qua sang truyện kế (không trừ lượt). Trên màn phát có ⏭ (bỏ truyện, tính lượt theo luật ≥60 s) và 🏠 (kết thúc phiên). Bỏ hẳn thao tác "nghe xong quay lại lưới chọn tiếp".
3. **Chế độ 🌙 Chỉ nghe dùng trình phát âm thanh** (thay WebView): lấy luồng audio của video bằng `youtube_explode_dart` 3.1.0 (client mặc định — đã thử: getManifest mặc định OK, ép androidVr/ios bị 403), ưu tiên `audio/mp4` (m4a) rồi webm/opus, phát bằng `just_audio` qua `audio_service` (^0.18.19) — dịch vụ nền + thông báo/khóa màn hình (tiêu đề truyện, ▶/⏸, không có nút next ngoài danh sách đã chọn). Phát tiếp khi tắt màn hình / app nền; giới hạn phiên vẫn áp dụng (đồng hồ thời gian thực đã có). Lỗi lấy luồng (mạng, video chặn) → `error` (bỏ qua truyện như trên). Không giữ màn hình sáng ở chế độ này (màn tự tắt theo cài đặt máy).
   - Chế độ 🎬 Xem video giữ WebView YouTube như cũ (chỉ phát khi app mở).
   - Gỡ bỏ cơ chế phát nền cũ (v1.1.0): công tắc `backgroundPlay`, JS ghi đè visibility, `BackgroundPlaybackService.kt` + MethodChannel + quyền riêng của nó (audio_service tự khai báo service/quyền cần thiết; giữ POST_NOTIFICATIONS + xin quyền khi bấm ▶ ở chế độ nghe). `StorySetup.fromJson` bỏ qua trường cũ.
4. **Màn nghe tối**: chế độ Chỉ nghe → nền **đen** (#000), nội dung rất mờ (Elsa + tên truyện + thanh tiến độ ở độ mờ ~25–35%, chữ xám tối), không tuyết, không sao lấp lánh; độ sáng màn hình app giảm xuống thấp (`screen_brightness` setApplicationScreenBrightness ≈ 0.05) khi vào màn nghe, khôi phục khi rời. Các nút ⏸/▶ ⏭ 🏠 vẫn thấy được (mờ nhưng ≥ 3:1).

## Global Constraints
- Nhánh tích hợp `feat/story-playlist`. Phát hành `1.2.0+14`, tag `v1.2.0`. Flutter 3.47.9.
- Interface trình phát giữ nguyên `StoryPlayerController` (lib/features/story/story_player.dart); `StoryPlayerFactory` đổi thành `({required bool controls, required bool audioOnly})` — Task B làm `AudioStoryPlayer implements StoryPlayerController` (buildView trả widget rỗng), Task A chọn audioOnly = (mode == listen).
- Không `dart format` toàn repo; `flutter analyze --no-fatal-infos` sạch; test xanh; vừa 360×640; `flutter build apk --release` thành công.

### Task A — Cổng giữ 3 s + danh sách phát + màn nghe tối (UI/logic: home, story_setup/grid/player/run/session/end, tests)
### Task B — Trình phát âm thanh nền (lib/features/story/audio_story_player.dart, audio_service handler, provider factory, android manifest/kotlin cleanup, screen_brightness helper interface `ScreenDimmer { dim(); restore(); }` + fake, tests của riêng nó)
### Task C (controller): gộp → review → 1.2.0+14 → PR → CI → merge → tag → cài máy nếu có.
