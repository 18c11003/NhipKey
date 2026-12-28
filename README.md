# NhipKey · Bộ gõ tiếng Việt cho macOS

**Gõ tiếng Việt xen tiếng Anh trên Mac. Quên bật VI? Cứu cả đoạn Telex hoặc VNI mà không phải gõ lại.**

[**Gõ thử ngay trên web**](https://18c11003.github.io/NhipKey/) · [**↓ Tải NhipKey 0.31.0 · DMG**](https://github.com/18c11003/NhipKey/releases/download/v0.31.0/NhipKey-0.31.0-macOS.dmg) · [ZIP](https://github.com/18c11003/NhipKey/releases/download/v0.31.0/NhipKey-0.31.0-macOS.zip) · [SHA-256 và ghi chú](https://github.com/18c11003/NhipKey/releases/tag/v0.31.0) · [English](docs/EN.md) · [Thảo luận](https://github.com/18c11003/NhipKey/discussions) · [GitHub Actions](https://github.com/18c11003/NhipKey/actions/workflows/build.yml)

macOS 13+ · Apple Silicon và Intel · Bộ gõ hoạt động ngoại tuyến · Chỉ tính năng nhận diện vùng nhập trong IDE cần Trợ năng

> **Bản thử nghiệm** dùng chữ ký ad hoc. ZIP cập nhật có thêm chữ ký Ed25519 của dự án. Chưa có Developer ID hoặc công chứng Apple. Nếu macOS chặn bản tải về, bạn có thể [kiểm tra mã và build tại máy](docs/GUIDE.md#build-tại-máy). Hãy giữ nguyên các cơ chế bảo vệ của macOS.

[**Thử thách gõ 60 giây →**](https://18c11003.github.io/NhipKey/battle/) · [**Đo Native Flow trên 152.000 mẫu →**](https://18c11003.github.io/NhipKey/benchmark/) · [Hướng dẫn thiết lập](docs/GUIDE.md#native-flow) · [Góp câu gõ sai](https://github.com/18c11003/NhipKey/issues/new/choose)

## Dùng NhipKey trong ứng dụng của bạn

[**Swift Package và Web SDK**](docs/SDK.md) · [**Bắt đầu đóng góp**](CONTRIBUTING.md) · [Báo lỗi SDK](https://github.com/18c11003/NhipKey/issues/new?template=sdk.yml)

Dùng `NhipKey().compose("chaof banj")` trong Swift hoặc `compose("chaof banj").result` trong JavaScript để nhận **chào bạn** ngay trên máy. Bản SDK 0.21.1 dùng engine của ứng dụng 0.21.0. Cài bằng `npm install nhipkey` từ [npm](https://www.npmjs.com/package/nhipkey), [tải gói từ GitHub](https://github.com/18c11003/NhipKey/releases/download/v0.21.1/nhipkey-0.21.1.tgz) hoặc dùng trực tiếp tệp [typing.js](docs/typing.js).

## Native Flow · macOS 0.31.0

**Thử ngay trên thanh địa chỉ Chrome.** Nhấn **⌘L** rồi gõ `ddawng nhaapj` bằng Telex. Bạn sẽ thấy **đăng nhập** ngay cả khi Chrome gợi ý địa chỉ sau phím `d` đầu tiên.

**Smart Bilingual 4.0** dùng từ đứng trước để phân biệt tên riêng, tên tệp và tiếng Việt. Bật **VI → Smart Bilingual → Telex** rồi gõ thử và nhấn **Space** để chốt từ.

| Phím gõ | Kết quả |
| --- | --- |
| `minhf muoons theme moojt theme mowis` | mình muốn thêm một theme mới |
| `nghe nhacj Queen` | nghe nhạc Queen |
| `queen maatj khaaur` | quên mật khẩu |
| `xem phim Cars` | xem phim Cars |
| `guiwr file theme.json` | gửi file theme.json |
| `tra tuwf car vaf car nhaf` | tra từ car và cả nhà |
| `queen nghiax laf gif` | queen nghĩa là gì |
| `minhf ddang timf light theme vaf theme thoong tin` | mình đang tìm light theme và thêm thông tin |

Khi đứng riêng, `car` vẫn thành **cả**. Để giữ nguyên một từ tiếng Anh, nhấn **⌥ ⇧ Space** trước khi gõ từ đó. [Xem tuỳ chọn gõ và hoàn tác](docs/GUIDE.md#smart-typing)

**Smooth Typing 3.0** kiểm tra lại vùng chữ khi bạn tiếp tục sau khoảng dừng, khi ứng dụng thêm gợi ý hoặc trước khi mở rộng macro. Nếu nội dung đã đổi, bộ gõ bỏ trạng thái cũ để tránh ghi đè.

**Developer Mode 3.0** giữ nguyên lệnh Git và đoạn mã giữa hai dấu backtick. Trong IDE, bạn có thể bật riêng nhận diện terminal, tìm kiếm và chat. Tính năng thử nghiệm này phụ thuộc vào thông tin giao diện do VS Code, Cursor hoặc Windsurf cung cấp.

**Sửa chính tả theo ý bạn** trong Studio → Smart Typing. Chọn **Thủ công**, **An toàn** hoặc **Cân bằng**. Khi bật đề xuất từ điển cá nhân, bạn có thể lưu, bỏ qua hoặc tạm ngừng gợi ý cho từng từ và ứng dụng.

**Typing Lab và [Battle 60 giây](https://18c11003.github.io/NhipKey/battle/)** cho bạn tự thử nhiều bộ gõ trên cùng bài. Chọn bộ gõ trên máy rồi chọn nhãn tương ứng. Tải ảnh kết quả hoặc sao chép huy hiệu Markdown sau một lượt Battle.

**Benchmark web** so sánh Native Flow trên trình duyệt với Web SDK trên cùng bộ mẫu. Kết quả phản ánh các mẫu tổng hợp và từ đơn, không đo độ trễ bàn phím macOS. Nếu NhipKey giúp bạn gõ thuận tay hơn, hãy tặng dự án một ⭐ trên GitHub.

## English Mastery · 0.20.0

**[Tra thử “develop”](https://18c11003.github.io/NhipKey/learn/#dict/develop)**. Chọn một nghĩa, nghe câu mẫu rồi lưu từ để ôn. Trong NhipKey Studio trên Mac, nhấn **⇧⌘L** để học ngoại tuyến. **⌘K** mở tra nhanh ngay trong bài học.

[![Tra develop, nghe ví dụ và tìm các từ cùng họ](https://github.com/18c11003/NhipKey/releases/download/v0.20.0/mastery.png)](https://18c11003.github.io/NhipKey/learn/#dict/develop)

1. **[Super Dictionary](https://18c11003.github.io/NhipKey/learn/#dict)** · Tra 50.000 mục Anh–Việt, 5.000 cụm kết hợp, 1.000 cụm động từ và 500 thành ngữ hoặc cách nói. Thử tìm `went`, `heavy rain` hoặc `break the ice`.
2. **[Smart Vocabulary](https://18c11003.github.io/NhipKey/learn/#cards)** · Ôn theo lịch FSRS-6, chọn một trong tám kiểu thẻ, luyện chính tả và họ từ. Có bộ từ cho công việc, môi trường và viết luận.
3. **[Luyện gõ 10 ngón](https://18c11003.github.io/NhipKey/learn/#master)** · 1.000 bài từ vị trí ngón đến câu hội thoại, Telex, VNI và code. Bật **Bản đồ lỗi** để tìm phím và tổ hợp cần tập.
4. **[Immersive English](https://18c11003.github.io/NhipKey/learn/#reader)** · Đọc PDF có lớp văn bản, TXT hoặc Markdown theo câu. Mở video có phụ đề SRT/VTT riêng để nghe, tra từ, gõ lại và đọc theo.
5. **[Daily Challenge](https://18c11003.github.io/NhipKey/learn/#race)** · Thử tốc độ gõ, từ vựng, nghe, code và tự đọc ba câu. Chia sẻ liên kết so kết quả và nhận ảnh kỷ niệm khi hoàn thành đủ 30 ngày.

15.000 mục có câu hoặc cụm từ ví dụ. 41.537 mục có cả hai phiên âm UK và US, gồm phiên âm ước tính có chú thích. Hình gợi nhớ dùng biểu tượng từ và chủ đề. Dữ liệu chưa được duyệt thủ công toàn bộ. Oxford và Cambridge chỉ là liên kết tra cứu bên ngoài. Tiến độ lưu riêng trên Mac và từng trình duyệt. [Hướng dẫn](docs/GUIDE.md#english-mastery) · [Nguồn dữ liệu](docs/learn/credits.txt)

### Personal English Coach

**[How fast can you type English?](https://18c11003.github.io/NhipKey/learn/#sprint)**

Gõ trong 60 giây, nhận kết quả WPM và độ chính xác. Chép huy hiệu vào README hoặc gửi liên kết để bạn bè thi cùng đề. Không cần đăng nhập.

1. **[Luyện phát âm](https://18c11003.github.io/NhipKey/learn/#speak)** · Nghe phân biệt 100 cặp từ, chọn trọng âm trong 50 từ, luyện lại các từ thiếu khi khớp lời. Có thể tự luyện mà không dùng mic.
2. **[Thử thách nghe](https://18c11003.github.io/NhipKey/learn/#listen)** · Đoán từ, điền chỗ trống, nghe chép từ A1 đến C2. Chuyển một câu khó sang Shadowing hoặc ôn lại câu vừa sai.
3. **[Luyện gõ 10 ngón](https://18c11003.github.io/NhipKey/learn/#master)** · Chọn **Bài gõ riêng** để luyện nhóm phím của ngón hay sai, từ khó và tối đa năm phím yếu. Có 1.000 bài cố định và Ghost để so với chính mình.
4. **[Smart Memory](https://18c11003.github.io/NhipKey/learn/#cards)** · Lịch ôn điều chỉnh theo từng thẻ. Xem số lượt dự kiến trong bảy ngày, tra 50.000 từ Anh–Việt và luyện tám kiểu thẻ.
5. **[Developer Challenge](https://18c11003.github.io/NhipKey/learn/#journey)** · Lộ trình 30 ngày với 30 bài gõ code, thành tích từng bài và huy hiệu GitHub theo tiến độ.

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
