# 🎨 Tô màu + 🃏 Lật thẻ tìm cặp — Plan (v1.3.0, cùng bản với cổng toán 1 chữ số + video quay ngang)

> REQUIRED SUB-SKILL: superpowers:subagent-driven-development. Task C (tô màu) và D (lật thẻ) chạy song song trong worktree riêng (gốc `main` 2a72176); controller gộp với nhánh `feat/gate-landscape` rồi phát hành.

## Global Constraints
- Phát hành `1.3.0+15`, tag `v1.3.0`. Flutter 3.47.9. Giao diện Noel hiện có (NoelBackground, BigButton viền đỏ/xanh, CounterPill, CharacterView 'elsa' có mũ Noel, NoelColors). Màn chính thêm 2 nút: 🎨 (`game_coloring` "Tô màu") và 🃏 (`game_memory` "Lật thẻ") — đặt trước 🌙; hàng 4 nút, vừa 360×640.
- Phần thưởng chung: dùng `completeRound(firstTry)`/session store như các trò khác (phiên `game: 'coloring'` / `'memory'`), +5/lượt, nhiệm vụ ngày.
- Câu nói mới thêm vào content/phrases.json (+version/manifest, requiredPhraseIds, `UtteranceKind` nếu có biến, coverage + parity tests). KHÔNG tạo giọng (controller tạo bằng VieNeu/Kokoro sau khi gộp) — voice coverage/parity tests chỉ được fail vì clip mới, liệt kê trong report.
- Không `dart format` toàn repo; `flutter analyze --no-fatal-infos` sạch; test xanh (trừ 2 test giọng như trên); `flutter build apk --debug` OK.

### Task C — 🎨 Tô màu (`lib/features/games/coloring/`, `content/packs/coloring.json`)
- 10 tranh vẽ bằng VÙNG (polygon/ellipse/path — định nghĩa trong JSON, khung đơn vị như nét chữ, tô bằng CustomPainter, viền đen dày; chạm → hit-test vùng → đổ màu cả vùng): người tuyết, cây thông, hộp quà, lâu đài, ông già Noel, tuần lộc, con mèo, bông hoa, ngôi nhà, Elsa đơn giản. Mỗi vùng có `id`, tên tiếng Việt + Anh (vd hat/mũ, scarf/khăn) để ra yêu cầu. Validator cho gói.
- Bảng 10 màu to (đỏ red, cam orange, vàng yellow, xanh lá green, xanh dương blue, tím purple, hồng pink, nâu brown, đen black, trắng white): chạm màu → Elsa đọc "Màu đỏ – Red!" ([vi "Màu đỏ"], [en "Red!"]).
- Màn chọn tranh (lưới thumbnail; tranh đã tô hiện bản tô). 2 chế độ (nút chọn trên màn chọn tranh): **Tô tự do** (↩ hoàn tác, 🗑 xóa hết, ✅ xong → lưu) và **Tô theo lời Elsa** (5 yêu cầu/lượt "Tô cái mũ màu đỏ nào!" = [vi "Tô"], [vi "<vùng vi>"], [vi "màu"], [vi "<màu vi>"], [vi "nào!"]; đúng vùng+màu → khen + firstTry/retry; sai màu/vùng → nhắc lại; xong 5 → màn thưởng).
- Lưu tranh đã tô: bảng DB mới hoặc ItemStats? → dùng bảng drift mới `coloring_pages(pageId PK, fills TEXT JSON, updatedAt)` (schema v5, migration từ v4 giữ dữ liệu, test migration), store interface + memory fake. Đặt lại tiến độ KHÔNG xóa tranh. Lâu đài (castle_screen) thêm nút 🖼️ "Phòng tranh" mở lưới tranh đã tô (xem lớn).
- Tests: hit-test vùng, đổ màu/hoàn tác/xóa, lưu & nạp lại, chế độ theo lời Elsa (đúng/sai), màn thưởng, migration, vừa 360×640.
- Commit `feat: coloring game with a castle gallery`.

### Task D — 🃏 Lật thẻ (`lib/features/games/memory/`)
- Thẻ úp (mặt sau Noel), lật 2 thẻ: giống → giữ ngửa, khen ngắn; khác → úp lại sau 1 s (không cho lật thẻ thứ 3 khi đang chờ). Mỗi lần lật: Elsa đọc tên tiếng Anh của hình (dùng clip `vocab` sẵn có nếu khớp, ví dụ phrase hiện có cho tên từ; nếu không có phrase chỉ đọc từ, thêm phrase `memory_word` [en "{word}!"]).
- Hình: 71 từ vựng hiện có (ảnh Fluent 3D, `ContentBundle.vocab`).
- Cấp: 1 = 4 thẻ (2 cặp), 2 = 6, 3 = 8, 4 = 12, 5 = 12 thẻ ghép HÌNH ↔ CHỮ (thẻ chữ hiện từ tiếng Anh to). Lên cấp khi hoàn thành màn với số lần lật ≤ 2×số cặp + 2; lưu cấp ở ItemStats khóa `memory:level` (như `compare:level`); đặt lại tiến độ → cấp 1.
- Thưởng: hoàn thành màn → `completeRound(firstTry: số cặp tìm được mà không lật sai trước đó…)` — đơn giản: firstTry = số cặp; trừ 1 cho mỗi 2 lần lật sai, tối thiểu 0; +5/lượt.
- Bố cục lưới tự co theo số thẻ, vừa 360×640 với 12 thẻ.
- Tests: logic xáo/cặp/lên cấp, chặn lật thẻ thứ 3, úp lại sau 1 s, cấp 5 hình↔chữ, màn thưởng, vừa 360×640.
- Commit `feat: memory card game`.

### Task E (controller): gộp feat/gate-landscape + C + D → tạo giọng → review → 1.3.0+15 → PR → CI → merge → tag → (cài máy nếu có).
