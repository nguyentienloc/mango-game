# Lâu đài Xoài — hướng dẫn cho Claude

App Flutter (Android) học chơi cho bé **Hoài An ("Xoài", tên tiếng Anh "An"), khoảng 5 tuổi**. Người ra yêu cầu là bố hoặc mẹ của bé, thường không rành kỹ thuật:
- Trả lời **tiếng Việt**, ngắn, dễ hiểu, tránh thuật ngữ. Mô tả thay đổi bằng thứ bé sẽ thấy/nghe trên máy.
- Yêu cầu giao diện/game mới mà còn mơ hồ → hỏi lại 1–2 câu ngắn, hoặc làm mockup HTML cho duyệt trước khi code.
- App chỉ dùng trong gia đình (sideload, không lên Play Store).

## Sản phẩm
- Chủ đề **Noel + Elsa**: `NoelBackground`, `BigButton` viền đỏ/xanh xen kẽ, `NoelColors`, `CharacterView('elsa')` đội mũ Noel, tuyết rơi toàn app. Giữ nguyên phong cách này cho màn mới.
- Màn chính: lưới nút emoji hàng 4 (`lib/features/home/home_screen.dart`). Trò chơi nằm trong `lib/features/games/<tên>/`.
- Thưởng: `completeRound(firstTry)` + session store (+❄️, nhiệm vụ ngày 🎁). Mọi màn phải vừa **360×640**.
- 🌙 Nghe truyện (YouTube) có cổng toán 1 chữ số cho bố mẹ; khu bố mẹ 🔒 (giữ nút) có Cập nhật app.

## Giọng nói & nội dung
- Câu Elsa nói nằm trong `content/phrases.json` (tăng `version` + manifest), gói nội dung JSON trong `content/packs/`, kiểm tra bằng `dart run tool/validate_content.dart`.
- Câu nói mới cần: `requiredPhraseIds` (nếu bắt buộc), `UtteranceKind` trong `utterances.dart` nếu có biến, test coverage/parity.
- Clip giọng tạo bằng `dart run tool/gen_voice.dart` (tiếng Việt: VieNeu-TTS "Trúc Ly" ở http://127.0.0.1:7860; tiếng Anh: Kokoro, đọc chậm 0.8). Server VieNeu chỉ chạy trên máy Mac: `cd ~/VieNeu-TTS && uv run vieneu-web` rồi gọi `/load_model`. Nếu server không chạy được → vẫn làm code, báo rõ "còn N câu chưa có giọng" (test giọng sẽ fail vì thiếu clip, chấp nhận tạm).
- **Elsa chỉ có 1 giọng**: câu thiếu clip thì app im lặng, không đọc bằng giọng máy (nghe thành 2 người). Vì vậy phải tạo đủ clip trước khi phát hành.
- **Elsa nói tiếng Anh** (mặc định, công tắc 🌍 trong 🔒): mỗi câu có tiếng Việt trong `phrases.json` phải có thêm `"en"` (trừ trò 🇻🇳). Màn chơi hỏi bằng `askThenHelp` (mixin `PromptHelp`) và dùng `sayWithHelp` khi bé sai 2 lần hoặc chạm vào Elsa để nghe thêm tiếng Việt.
- File được `utterances.dart` import phải là Dart thuần (không `dart:ui`).

## Cách làm việc
- Làm trên **nhánh mới** (`feat/...`), không commit thẳng `main`. Không `dart format` toàn repo.
- Trước khi báo xong: `flutter analyze --no-fatal-infos` sạch, `flutter test` xanh, `dart run tool/validate_content.dart` OK.
- Xong việc: push nhánh → tạo PR → chờ CI xanh → merge.
- **Phát hành bản mới** (khi người dùng bảo "tạo bản update"): tăng `version` trong `pubspec.yaml` (x.y.z+build, build tăng 1) → PR → merge → `git tag vX.Y.Z && git push origin vX.Y.Z` → workflow "Release APK" build APK lên GitHub Releases → trên máy bé: 🔒 → Cập nhật.
- Cài thử lên điện thoại đang cắm cáp: `adb devices -l`, tải APK từ release (`gh release download`), `adb install -r`. Chú ý chọn đúng máy (có thể có TV/máy khác cùng hiện).
- Flutter ghim 3.47.9 trong CI.

## Bảo mật (bắt buộc)
- Không đọc/in/commit nội dung `~/.config/xoai/*` (khóa API) hay keystore `~/.xoai-keystore/`; công cụ tự đọc, không truyền khóa qua dòng lệnh.
- Không thêm dòng attribution vào commit/PR.
