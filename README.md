![NhipKey — Bộ gõ tiếng Việt cho macOS](docs/banner.svg)

# NhipKey

**Gõ Telex và VNI trên Mac, không cần cấp quyền Trợ năng hay Theo dõi đầu vào.** NhipKey là nguồn nhập viết bằng Swift và InputMethodKit. Bạn có thể thử trước trong NhipKey Studio mà chưa cần đổi bàn phím.

[**Tải bản thử nghiệm**](https://github.com/18c11003/NhipKey/releases) · [English guide](docs/EN.md) · [Báo lỗi gõ dấu](https://github.com/18c11003/NhipKey/issues/new/choose) · [Build trên macOS](https://github.com/18c11003/NhipKey/actions/workflows/build.yml)

| Telex | VNI | Kết quả |
| --- | --- | --- |
| `Tooi yeeu tieengs Vieetj!` | `To6i ye6u tie61ng Vie65t!` | Tôi yêu tiếng Việt! |
| `dduowngf` | `d9uo72ng` | đường |
| `Nguyeexn` | `Nguye64n` | Nguyễn |
| `buooir sangs` | `buo63i sa1ng` | buổi sáng |

## Thử trong một phút

1. Tải ZIP cho **macOS 13+** (Apple Silicon và Intel) ở [Releases](https://github.com/18c11003/NhipKey/releases), giải nén và mở **NhipKey Studio.app**.
2. Chọn **ABC** trên thanh menu macOS. Tạm dừng bộ gõ khác để tránh xử lý hai lần.
3. Chọn Telex hoặc VNI trong Studio rồi bấm **Ví dụ**. Sửa ô trên và xem kết quả ở ô dưới. **Sao chép** sẽ ghi kết quả vào clipboard.

Bản thử nghiệm ký ad hoc, chưa có chữ ký Developer ID hoặc công chứng của Apple. macOS có thể chặn app tải từ mạng. Nếu gặp tình huống này, hãy [build tại máy](#build-tại-máy) sau khi kiểm tra mã nguồn. Giữ nguyên các cơ chế bảo vệ của macOS.

## Dùng trong ứng dụng khác

1. Mở **NhipKey Studio.app** và nhấn **Cài bộ gõ**. Studio kiểm tra gói đi kèm, chép vào `~/Library/Input Methods/` và đăng ký cho tài khoản hiện tại. Không cần mật khẩu quản trị.
2. Nếu thấy **Cần thêm nguồn nhập**, chọn **Mở Bàn phím… → Nhập văn bản → Sửa → +**. Tìm **NhipKey** trong nhóm **Tiếng Việt**, rồi chọn **Thêm**. Nếu NhipKey chưa xuất hiện, hãy lưu công việc và đăng xuất rồi đăng nhập lại.
3. Chọn **NhipKey** trên menu nguồn nhập và chọn **Telex** hoặc **VNI**. Nếu ứng dụng đang mở vẫn hiện phím gốc, chọn lại NhipKey và mở lại ứng dụng sau khi lưu. Các tuỳ chọn gõ thử trong Studio chỉ ảnh hưởng đến cửa sổ đó.

Để **cập nhật**, thoát Studio cũ, mở Studio trong bản tải mới rồi bấm **Cập nhật bộ gõ**. Đăng xuất và đăng nhập lại nếu macOS vẫn giữ phiên bản cũ.

### Chuyển nhanh giữa tiếng Việt và tiếng Anh

Giữ **NhipKey** làm nguồn nhập, đặt con trỏ vào ô đang viết, nhấn **Ctrl + Shift** rồi thả cả hai phím. Nhấn lại để chuyển về. Với Telex, gõ `tieengs` sẽ ra **tiếng** khi thanh menu hiện **VI** và giữ nguyên **tieengs** khi hiện **EN**. Dùng thêm phím khác trong tổ hợp sẽ huỷ thao tác chuyển.

Nhấp **VI** hoặc **EN** ở góc trên bên phải để bật, tắt tiếng Việt hoặc đổi kiểu gõ. Chọn **Telex** hoặc **VNI** sẽ bật lại tiếng Việt. Bạn cũng có thể mở các tuỳ chọn này từ menu nguồn nhập macOS. Nếu thấy **–**, bấm vào đó rồi chọn **Chọn NhipKey**.

**Ghi nhớ theo ứng dụng** mặc định bật. Ví dụ, chọn **EN** trong VS Code và **VI · Telex** trong Chrome. Mỗi lần quay lại, NhipKey dùng chế độ và kiểu gõ đã chọn riêng cho ứng dụng đó. Tắt mục này để dùng chung một thiết lập. Nếu có xung đột phím tắt, bỏ chọn **Phím tắt Ctrl + Shift**.

### Khi đang viết

- **Delete** hoàn tác từng phím gốc. Với `as` → **á**, nhấn Delete một lần để trở về **a**.
- **Esc** chốt nguyên văn từ đang gõ.
- **Dấu kiểu mới** chuyển giữa **hòa, thủy** và **hoà, thuỷ**.
- **Khôi phục từ sai cấu trúc** trả lại chuỗi gốc khi kết thúc một từ không khớp quy tắc âm tiết. Tắt mục này nếu hay viết tên riêng hoặc từ mượn.

| Phím | Sắc, huyền, hỏi, ngã, nặng | Bỏ dấu thanh | Đổi chữ |
| --- | --- | --- | --- |
| Telex | `s f r x j` | `z` | `aa aw dd ee oo ow uw` |
| VNI | `1 2 3 4 5` | `0` | `a6 a8 d9 e6 o6 o7 u7` |

**Gỡ bộ gõ** bằng cách chọn ABC rồi bấm **Gỡ…** trong Studio. Xác nhận đưa bộ gõ vào Thùng rác. Nếu macOS vẫn đang dùng NhipKey, hãy bỏ nó khỏi danh sách nguồn nhập trước khi thử lại. Studio và tuỳ chọn cá nhân được giữ lại.

## Đã thử trên Mac

Bản 0.2.0 xử lý từng phím mới dựa trên phần từ đã gõ. Ví dụ, cả `ruouwj` và `ruou75` đều cho **rượu** khi phím dấu móc đến sau cả cụm nguyên âm.

| Ứng dụng | Kết quả trên Apple Silicon |
| --- | --- |
| Chrome 159 | Đúng câu mẫu Telex và VNI trong ô văn bản. Đã thử Delete, Esc và dấu câu trong vùng soạn thảo định dạng. |
| VS Code 1.142 | Sau khi mở lại, cả hai kiểu gõ cho tệp UTF-8 khớp từng ký tự, kể cả xuống dòng và sửa dấu. |
| Word 16.115.3 | Đúng câu mẫu Telex và VNI trong ô Search. Word ở chế độ chỉ xem nên chưa xác minh phần thân tài liệu. |

Mỗi lượt gõ liên tục 162 phím, tương ứng ba lần câu “đường phố cứu lưu hươu rượu tiếng việt”. Lần đầu sau khi thêm nguồn nhập, VS Code và Word vẫn hiện phím gốc. Kết quả trên ghi nhận sau khi mở lại VS Code và lấy lại tiêu điểm trong Word. Các lượt này chưa bao phủ mọi trình soạn thảo hoặc máy Intel.

## Dữ liệu và giới hạn

- [Bộ gõ](Sources/InputMethod) dùng vùng soạn thảo tạm của macOS. Tối đa 32 phím mỗi lượt, không ghi nhật ký nội dung, không cài bộ nghe phím toàn hệ thống và không dùng mạng. UserDefaults lưu tuỳ chọn và mã định danh ứng dụng có thiết lập riêng.
- [Studio](Sources/Studio) xử lý nội dung ngay trong cửa sổ. App chỉ ghi clipboard khi bạn bấm Sao chép.
- Một số ứng dụng có thể gạch chân từ đang soạn hoặc xử lý vùng soạn thảo khác TextEdit. Việc nhận dạng tiếng Anh dựa trên quy tắc, có thể sai với từ ngắn. Hiện chỉ xuất Unicode, chưa có macro hay chuyển mã văn bản cũ.

## Build tại máy

Cần Xcode Command Line Tools với Swift 5.9 trở lên. Không có thư viện bên thứ ba.

```sh
git clone https://github.com/18c11003/NhipKey.git
cd NhipKey
./scripts/build.sh
open "dist/NhipKey Studio.app"
```

Script build hai app Universal trong `dist/`, ký ad hoc và kiểm tra chữ ký. Chọn **Cài bộ gõ** trong Studio. Để tạo ZIP từ một commit sạch, chạy `./scripts/package.sh`.

## Cùng cải thiện NhipKey

Nếu gặp lỗi, hãy gửi [một ví dụ tối giản](https://github.com/18c11003/NhipKey/issues/new/choose) kèm chuỗi phím, kết quả mong muốn, ứng dụng và phiên bản macOS. Dùng ví dụ giả lập, tránh đưa dữ liệu riêng tư vào issue công khai. Nếu bộ gõ giúp bạn viết tiếng Việt dễ hơn, hãy tặng dự án một ⭐.

Cảm ơn [OpenKey của Mai Vũ Tuyên](https://github.com/tuyenvm/OpenKey) và [open-key.org](https://open-key.org/) đã gợi ý các tình huống sử dụng. NhipKey có bộ xử lý Swift độc lập và dùng [InputMethodKit](https://developer.apple.com/documentation/inputmethodkit) của Apple.

## Giấy phép

NhipKey được phát hành theo [GNU GPL phiên bản 3](LICENSE) (`GPL-3.0-only`), không kèm bảo hành trong phạm vi luật cho phép. Bạn có quyền sửa đổi và phân phối lại theo giấy phép này. Xem [thông báo bản quyền và nguồn tham khảo](NOTICE.txt). Mỗi ZIP do dự án phát hành kèm mã nguồn và script build trong thư mục `Source/`.
