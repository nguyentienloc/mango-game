# 🌍 Chuyển dần sang tiếng Anh — Kế hoạch (mức 3 làm trong v1.4.0)

**Mục tiêu:** Elsa nói tiếng Anh nhiều dần, cuối cùng hoàn toàn bằng tiếng Anh, mà Xoài vẫn luôn hiểu phải làm gì.

## 4 mức, bố mẹ chỉnh ở 🔒 → "Mức tiếng Anh"
| Mức | Elsa nói | Khi bé làm sai / chạm vào Elsa |
|---|---|---|
| 1 Song ngữ | như hiện tại | như hiện tại |
| 2 Anh trước, Việt sau | mỗi câu: tiếng Anh rồi nghĩa tiếng Việt; câu ngắn quen thuộc (khen, thử lại, về lâu đài) chỉ tiếng Anh | nhắc lại cả hai |
| 3 Tiếng Anh, Việt giúp | chỉ tiếng Anh | tiếng Anh, rồi tiếng Việt nếu sai lần 2 hoặc im 8 giây |
| 4 Toàn tiếng Anh | chỉ tiếng Anh | nhắc lại chậm hơn + hình gợi ý (thẻ đúng phát sáng) |

- Bố mẹ tự nâng mức, app không tự nâng. Có nút nghe thử.
- Câu tiếng Anh ngắn, lặp lại, cùng mẫu: "Find the …!", "Let's write …!", "Color the hat red!", "Which side has more?", "Try again!", "Let's go home!".
- Khu bố mẹ, tên truyện và trò 🇻🇳 (chữ cái, dấu) vẫn tiếng Việt vì trò này dạy tiếng Việt.

## Các bản phát hành
1. **v1.4.0 — mức 1 và 2.** Mỗi câu trong `phrases.json` có thêm phần tiếng Anh; bộ chọn câu theo mức nằm trong `VoiceService`/`buildUtterance` (một chỗ, các trò không phải sửa); cài đặt lưu DB; số tiếng Anh 100–999; tạo giọng Kokoro.
2. **v1.5.0 — mức 3.** Trợ giúp tiếng Việt khi sai lần 2, im 8 giây hoặc chạm Elsa, cho mọi trò.
3. **v1.6.0 — mức 4.** Gợi ý bằng hình ở mọi trò; thêm truyện và bài hát tiếng Anh; so sánh và nói chuyện bằng tiếng Anh hoàn toàn.

**Cập nhật 22/12:** bố Xoài chọn làm thẳng mức 3. v1.4.0 có mức 1 và mức 3 (công tắc trong 🔒, mặc định mức 3); bỏ qua mức 2. Còn lại: mức 4.

## Khi nào nâng mức
Khi bé làm đúng ngay lần đầu khoảng 8/10 câu mà không cần nghe phần tiếng Việt, trong khoảng một tuần. Thấy bé nản thì hạ lại một mức.
