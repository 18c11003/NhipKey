# NhipKey · Bộ gõ tiếng Việt cho macOS

**Gõ tiếng Việt xen tiếng Anh trên Mac. Quên bật VI? Cứu cả đoạn Telex hoặc VNI mà không phải gõ lại.**

[**Gõ thử ngay trên web**](https://18c11003.github.io/NhipKey/) · [**↓ Tải NhipKey 0.17.0 · DMG**](https://github.com/18c11003/NhipKey/releases/download/v0.17.0/NhipKey-0.17.0-macOS.dmg) · [ZIP](https://github.com/18c11003/NhipKey/releases/download/v0.17.0/NhipKey-0.17.0-macOS.zip) · [SHA-256 và ghi chú](https://github.com/18c11003/NhipKey/releases/tag/v0.17.0) · [English](docs/EN.md) · [Thảo luận](https://github.com/18c11003/NhipKey/discussions) · [GitHub Actions](https://github.com/18c11003/NhipKey/actions/workflows/build.yml)

macOS 13+ · Apple Silicon và Intel · Bộ gõ hoạt động ngoại tuyến · Chỉ tính năng tự nhận diện terminal cần Trợ năng

> **Bản thử nghiệm** dùng chữ ký ad hoc. ZIP cập nhật có thêm chữ ký Ed25519 của dự án. Chưa có Developer ID hoặc công chứng Apple. Nếu macOS chặn bản tải về, bạn có thể [kiểm tra mã và build tại máy](docs/GUIDE.md#build-tại-máy). Hãy giữ nguyên các cơ chế bảo vệ của macOS.

## Speak & Listen · 0.17.0

**[Thử ngay với ship và sheep](https://18c11003.github.io/NhipKey/learn/#speak)** · [Nói đuổi](https://18c11003.github.io/NhipKey/learn/#shadow) · [Luyện 10 ngón](https://18c11003.github.io/NhipKey/learn/#master) · [Lộ trình 30 ngày](https://18c11003.github.io/NhipKey/learn/#journey)

Chọn **ship** rồi **sheep** để nghe hai nguyên âm. Chọn lại từ muốn luyện, bấm **Ghi âm**, đọc từ đó rồi bấm **So sánh** để nghe mẫu và giọng của bạn nối tiếp nhau. Bạn có thể nghe mẫu mà không mở micrô.

[![Hai từ ship và sheep trong bài luyện phát âm](https://github.com/18c11003/NhipKey/releases/download/v0.17.0/studio.png)](https://18c11003.github.io/NhipKey/learn/#speak)

1. **Luyện nói** với 100 cặp từ, 500 từ và 200 câu. Chọn giọng Anh hoặc Mỹ. **Khớp lời** so sánh từ nhận diện được với câu mẫu khi thiết bị hỗ trợ nhận diện cục bộ. Điểm này không đánh giá từng âm vị.
2. **Shadowing** có 3.000 câu trong 400 đoạn hội thoại dựa trên 30 mẫu. Đặt hai mốc A–B để lặp đoạn, đóng vai B hoặc chuyển sang gõ chính tả.
3. **Luyện gõ 10 ngón** có 500 bài. Bật **Ghost** khi luyện lại để đua với lần nhanh nhất của bạn. Xem nhịp gõ từng giây và độ chính xác từng ngón.
4. **[Từ điển Anh–Việt](https://18c11003.github.io/NhipKey/learn/#dict)** có 30.000 từ kèm IPA, 15.000 ví dụ hoặc cụm từ song ngữ riêng biệt trên 6.389 mục và 7.198 từ có nhãn trình độ. [Ôn thẻ](https://18c11003.github.io/NhipKey/learn/#cards) theo sáu cách.
5. **Lộ trình** gợi ý bài học theo sáu mục tiêu. Chọn **English for Developers** để luyện nghe, nói, gõ, từ vựng và ôn lỗi trong 30 ngày học.

Trong **NhipKey Studio**, nhấn **⇧⌘L** để học ngoại tuyến. Chọn **ABC** hoặc **EN** để gõ phím gốc. NhipKey không tải bản thu lên máy chủ. Studio và trình duyệt lưu tiến bộ riêng trên thiết bị. [Hướng dẫn](docs/GUIDE.md#speak--listen) · [Nguồn dữ liệu](docs/learn/credits.txt) · [Kết quả kiểm tra](docs/COMPATIBILITY.md)

## Smart Productivity · 0.12.0

**[Mở Playground](https://18c11003.github.io/NhipKey/)** rồi chọn **Viết code**. Thử `user_id // chaof banj` → **user_id // chào bạn**. Bạn có thể đổi sang VNI hoặc thử kiểu dấu **hòa / hoà** ngay trên điện thoại. Nội dung được xử lý tại trình duyệt.

Trong **NhipKey Studio**, nhấn **⇧⌘P** để mở **Tiện ích nhanh**.

- **Emoji & ký hiệu** — tìm `trai tim`, `mui ten` hoặc `phim command` để sao chép ❤️, → hoặc ⌘.
- **Đoạn mẫu** — lưu lời nhắn, đoạn mã và ghi chú có ngày giờ. Chọn một mẫu để sao chép rồi dán bằng ⌘V.
- **Clipboard** — khi bạn bật, Studio giữ tối đa 20 mục văn bản trong bộ nhớ trong 15 phút. Mặc định tắt. Hãy tắt trước khi sao chép thông tin nhạy cảm.
- **Smart Context** — đặt chế độ riêng cho nhóm trình duyệt và IDE, mở rộng nhận diện terminal. Cấu hình từng ứng dụng được ưu tiên.

<p align="center">
  <img width="740" src="https://github.com/18c11003/NhipKey/releases/download/v0.12.0/symbols.png" alt="Bảng emoji và ký hiệu trong Tiện ích nhanh, có ô tìm kiếm tiếng Việt">
</p>

[Hướng dẫn và giới hạn của 5 tính năng](docs/GUIDE.md#smart-productivity) · [Kết quả kiểm tra](docs/COMPATIBILITY.md)

## Cứu văn bản

| Bản gốc | Công cụ | Kết quả |
| --- | --- | --- |
| `Minhf ddax fix bug, banj review giups nhes!` | Telex | **Mình đã fix bug, bạn review giúp nhé!** |
| `tie61ng Vie65t` | VNI | **tiếng Việt** |
| `Đà Nẵng 2026` | Bỏ dấu | `Da Nang 2026` |
| `Đà Nẵng • Cẩm nang du lịch 2026` | Tạo slug | `da-nang-cam-nang-du-lich-2026` |

**Thử ngay trong Studio** với **⇧⌘R → Thử ví dụ**. Chưa cần cài nguồn nhập hay cấp quyền Trợ năng. Mở **Duyệt từng từ…** để bỏ chọn bất kỳ từ nào rồi sao chép kết quả. Có thể chọn văn bản trong ứng dụng hỗ trợ và mở **Dịch vụ → Cứu văn bản với NhipKey**.

<p align="center">
  <img width="775" src="https://github.com/18c11003/NhipKey/releases/download/v0.11.0/rescue.png" alt="Studio xem trước năm từ Telex được chuyển, giữ nguyên fix bug, user_id và đường dẫn">
</p>

Công cụ xử lý văn bản thuần trên máy và giữ nguyên tài liệu nguồn. Cần có phím dấu Telex hoặc VNI để khôi phục. [Xem giới hạn và cách dùng](docs/GUIDE.md#cứu-văn-bản).

## Gõ hằng ngày

<p align="center">
  <img width="625" src="https://github.com/18c11003/NhipKey/releases/download/v0.8.0/demo.gif" alt="15 giây trong Gõ thử của Studio, từ minhf fix bug đến chú thích mã nguồn và VNI">
</p>

- **Gõ song ngữ** — Smart English 2.0 giữ mạch câu qua tên riêng. Thử `this NhipKey beta is great` và `app laf gif` → **app là gì**.
- **Khôi phục một từ** — gõ `tieengs`, nhấn Space rồi **⌥ Esc** trong 4 giây để lấy lại phím gốc ở ứng dụng hỗ trợ.
- **VS Code** — tuỳ chọn tự chuyển sang **> EN** khi nhận diện ô nhập của terminal và khôi phục chế độ editor khi quay lại. Bật trong **Smart Typing** nếu đồng ý cấp quyền. Từ macOS 27.3, yêu cầu quyền được giới hạn theo ứng dụng. Kiểm tra chỉ báo trước khi gõ lệnh. Có thể dùng Terminal Mode thủ công mà không cấp quyền.
- **Chỉ báo VI/EN** — hiện cạnh dấu nháy trong 0,65 giây khi chuyển ngôn ngữ.
- **Đặt dấu** — chọn độc lập **hòa / hoà**, **khỏe / khoẻ**, **thủy / thuỷ** cho cả Telex và VNI.

[Thiết lập và giới hạn](docs/GUIDE.md#smart-typing) · [Kết quả kiểm thử từng phiên bản](docs/COMPATIBILITY.md)

## Bắt đầu

1. Mở DMG hoặc giải nén ZIP rồi mở **NhipKey Studio.app → Bắt đầu**. Chọn **Đặt vào Applications** nếu cần, thoát rồi mở bản trong `~/Applications`. Đã dùng v0.7.0 trở lên? Mở **Cập nhật** trong Studio hiện tại để nâng cấp.
2. Tạm tắt bộ gõ khác. Bấm **Cài bộ gõ**, sau đó **Chọn NhipKey**. Nếu chưa thấy nguồn nhập, vào **Bàn phím → Nhập văn bản → Sửa → +** rồi thêm NhipKey trong nhóm Tiếng Việt.
3. Chọn **VI** trong TextEdit, gõ một trong các ví dụ dưới đây rồi nhấn **Space**. Nhấn và thả **Ctrl + Shift** để đổi VI/EN. Bạn cũng có thể thử trong **Studio → Gõ thử** ở chế độ ABC trước khi cài nguồn nhập.

| Muốn viết | Telex | VNI |
| --- | --- | --- |
| tiếng Việt | `tieengs Vieetj` | `tie61ng Vie65t` |
| mình fix bug | `minhf fix bug` | `mi2nh fix bug` |
| user_id // chào bạn | `user_id // chaof banj` | `user_id // cha2o ba5n` |

## Khi NhipKey đoán sai

- **Sửa một lần** bằng **Esc** để giữ phím gốc hoặc **Shift + Space** để ép dấu khi đang gõ trong Smart Bilingual và Developer Mode. Thử `as` → **á**.
- **Ghi nhớ cho lần sau** trong **Gõ thử**. Chọn từ dưới kết quả, bấm **Luôn giữ nguyên** hoặc **Luôn gõ tiếng Việt**. Bấm **Bỏ** để xoá quy tắc. Studio cảnh báo nếu từ trùng macro.
- **Tuỳ chỉnh từng ứng dụng** trong **Ứng dụng**. Ví dụ, dùng Smart Bilingual cho Chrome, Thuần Việt cho Word và Developer Mode cho VS Code. Terminal, iTerm2 và Ghostty mặc định EN khi bật ghi nhớ. Dùng **Tương thích** để đổi nhanh VI/EN và điều chỉnh kiểm tra vùng chữ.

| Bắt đầu | Smart Typing | Gõ tắt và macro |
| :---: | :---: | :---: |
| ![Kiểm tra cài đặt](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/setup.png) | ![Tuỳ chỉnh Smart Typing](https://github.com/18c11003/NhipKey/releases/download/v0.10.1/smart.png) | ![Mẫu ghi chú và lịch hẹn](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/macros.png) |

[Hướng dẫn đầy đủ](docs/GUIDE.md) · [Cập nhật và khôi phục](docs/GUIDE.md#cập-nhật-tự-động) · [Kết quả thử trên Mac](docs/COMPATIBILITY.md) · [Gỡ bộ gõ](docs/GUIDE.md#khi-đang-viết)

## Quyền riêng tư và phản hồi

Bộ gõ không ghi nhật ký phím. Từ điển và macro nằm trên máy. Studio có thể kiểm tra bản phát hành trên GitHub mỗi ngày khi đang chạy. Bạn có thể tắt trong **Cập nhật**. [Chi tiết dữ liệu và giới hạn](docs/GUIDE.md#dữ-liệu-và-giới-hạn).

Nếu gặp lỗi, hãy tạo ví dụ giả trong **Gõ thử → Sao chép ca lỗi…**, đọc lại, bổ sung kết quả mong muốn và dán vào [mẫu báo lỗi](https://github.com/18c11003/NhipKey/issues/new?template=typing.yml). Studio không tự gửi báo cáo. Dự án đang tìm 10 người [thử bản beta](docs/BETA.md), đặc biệt trên máy Intel và Word có quyền chỉnh sửa.

Nếu đã gõ được câu đầu tiên và thấy NhipKey hữu ích, bạn có thể **⭐ Star** để giúp người dùng Mac khác tìm thấy dự án.

Cảm ơn [OpenKey của Mai Vũ Tuyên](https://github.com/tuyenvm/OpenKey) và [open-key.org](https://open-key.org/) đã gợi ý các tình huống sử dụng. NhipKey có bộ xử lý Swift độc lập và dùng [InputMethodKit](https://developer.apple.com/documentation/inputmethodkit) của Apple.

## Giấy phép

NhipKey được phát hành theo [GNU GPL phiên bản 3](LICENSE) (`GPL-3.0-only`), không kèm bảo hành trong phạm vi luật cho phép. Bạn có quyền sửa đổi và phân phối lại theo giấy phép này. Xem [thông báo bản quyền và nguồn tham khảo](NOTICE.txt). Mỗi ZIP do dự án phát hành kèm mã nguồn và script build trong thư mục `Source/`.
