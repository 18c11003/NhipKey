# NhipKey · Bộ gõ tiếng Việt cho macOS

**Gõ tiếng Việt xen tiếng Anh trên Mac. Quên bật VI? Cứu cả đoạn Telex hoặc VNI mà không phải gõ lại.**

[**Gõ thử ngay trên web**](https://18c11003.github.io/NhipKey/) · [**↓ Tải NhipKey 0.16.0 · DMG**](https://github.com/18c11003/NhipKey/releases/download/v0.16.0/NhipKey-0.16.0-macOS.dmg) · [ZIP](https://github.com/18c11003/NhipKey/releases/download/v0.16.0/NhipKey-0.16.0-macOS.zip) · [SHA-256 và ghi chú](https://github.com/18c11003/NhipKey/releases/tag/v0.16.0) · [English](docs/EN.md) · [Thảo luận](https://github.com/18c11003/NhipKey/discussions) · [GitHub Actions](https://github.com/18c11003/NhipKey/actions/workflows/build.yml)

macOS 13+ · Apple Silicon và Intel · Bộ gõ hoạt động ngoại tuyến · Chỉ tính năng tự nhận diện terminal cần Trợ năng

> **Bản thử nghiệm** dùng chữ ký ad hoc. ZIP cập nhật có thêm chữ ký Ed25519 của dự án. Chưa có Developer ID hoặc công chứng Apple. Nếu macOS chặn bản tải về, bạn có thể [kiểm tra mã và build tại máy](docs/GUIDE.md#build-tại-máy). Hãy giữ nguyên các cơ chế bảo vệ của macOS.

## English Immersion · 0.16.0

**[Nghe hội thoại](https://18c11003.github.io/NhipKey/learn/#listen)** · **[Luyện 10 ngón](https://18c11003.github.io/NhipKey/learn/#master)** · **[Ôn lỗi](https://18c11003.github.io/NhipKey/learn/#review)** · **[Thử thách hôm nay](https://18c11003.github.io/NhipKey/learn/#race)**

Dành hai phút thử bài **Lập trình → B1 → Rà soát mã**. Bấm ▶, gõ câu bạn nghe rồi nhấn **Enter**. Thử bỏ sót một từ, sau đó mở **Ôn lỗi** để luyện lại từ đó.

[![Listening Studio với câu hỏi về rà soát mã và phụ đề Anh–Việt](https://github.com/18c11003/NhipKey/releases/download/v0.16.0/academy.png)](https://18c11003.github.io/NhipKey/learn/#listen)

1. **Listening Studio** có 1.000 câu trong 200 đoạn hội thoại luyện theo 20 mẫu. Chọn UK hoặc US, từng cụm, từng câu hoặc cả đoạn. Thử tệp MP3 hoặc WAV của bạn kèm phụ đề SRT hoặc VTT.
2. **Luyện gõ** với 300 bài, gồm 80 bài mã nguồn và dòng lệnh. Đo trình độ, bật chế độ tập trung và tập lại các cặp phím chậm.
3. **[Từ điển Anh–Việt](https://18c11003.github.io/NhipKey/learn/#dict)** có 20.000 từ kèm IPA, 10.000 ví dụ hoặc cụm từ song ngữ trên 5.719 mục và 6.732 từ có nhãn trình độ.
4. **Ôn lỗi** ưu tiên từ hay sai khi nghe, gõ hoặc lật thẻ. Chọn nhìn và nhớ, nghe và viết, điền từ hoặc Việt → Anh.
5. **Daily Challenge** gồm 60 giây gõ, 5 câu nghe, 10 từ và một lượt gõ code. Chia sẻ điểm tự báo cáo bằng liên kết, ảnh PNG hoặc huy hiệu README.

Trong **NhipKey Studio**, nhấn **⇧⌘L** để học ngoại tuyến. Chọn **ABC** hoặc **EN** để gõ phím gốc. Trình duyệt và Studio lưu tiến bộ riêng trên thiết bị. [Hướng dẫn](docs/GUIDE.md#english-immersion) · [Nguồn dữ liệu](docs/learn/credits.txt) · [Kết quả kiểm tra](docs/COMPATIBILITY.md)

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
