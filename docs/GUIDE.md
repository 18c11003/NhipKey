# Hướng dẫn NhipKey Studio

[Trang chủ](../README.md) · [Cài đặt](../README.md#bắt-đầu) · [English](EN.md)

## Tương thích

Mở **NhipKey Studio → Tương thích**. Bấm nút **VI/EN** trên từng dòng để đổi ngôn ngữ. Nếu đang dùng thiết lập chung, bật **Ghi nhớ theo ứng dụng** trước. Nút **⋯** mở cấu hình chi tiết.

| Kiểm tra vùng chữ | Khi nào nên dùng |
| --- | --- |
| Tự động | Bắt đầu với thiết lập đề xuất của từng ứng dụng. |
| Tăng cường | Đối chiếu vùng chữ theo cách ứng dụng hỗ trợ. Chrome và VS Code kiểm tra khi sửa, tạm dừng và chốt từ. Word chấp nhận dấu Unicode tổ hợp. |
| Cơ bản | Giảm số lần kiểm tra nếu ứng dụng bị trễ. Vẫn kiểm tra độ dài vùng chữ khi chốt. |

**Đặt lại kiểm tra vùng chữ** đưa năm ứng dụng trong bảng về Tự động. Cấu hình ngôn ngữ và macro vẫn được giữ. **Kiểm tra lại** đọc lại thiết lập hiện tại.

### Terminal Mode trong VS Code

1. Mở menu **VI/EN → Terminal Mode** hoặc bật công tắc trong **Tương thích**. Dấu `>` trên thanh menu cho biết đang dùng chế độ này. Mỗi lần bật sẽ bắt đầu ở **EN**. Hãy dùng EN cho lệnh cần giữ chính xác.
2. Dùng phím tắt chuyển ngôn ngữ nếu cần gõ tiếng Việt. Cả **> VI** và **> EN** đều chặn mở rộng macro. Kiểu gõ Telex/VNI vẫn dùng thiết lập của ứng dụng.
3. Tắt Terminal Mode khi trở về editor để khôi phục ngôn ngữ và quyền dùng macro của editor. Lựa chọn được lưu trên máy. VS Code và VS Code Insiders có thiết lập riêng, với Insiders hãy dùng menu VI/EN.

NhipKey nhận cùng mã ứng dụng cho terminal và editor. Chế độ này tác động tới mọi cửa sổ của ứng dụng đã chọn, kể cả khi bạn chuyển vùng bằng chuột. NhipKey không đọc nội dung lệnh để phân biệt hai vùng.

## Cấu hình và trao đổi macro

- **Ứng dụng** cho phép đặt VI/EN, Telex/VNI, chế độ gõ, gõ tắt và kiểm tra con trỏ riêng cho mỗi app. Chọn ứng dụng có sẵn hoặc bấm **Thêm ứng dụng…** để chọn tệp .app. **Đặt lại ứng dụng** chỉ xoá cấu hình của ứng dụng đó. Khi tắt ghi nhớ, ngôn ngữ, kiểu gõ và chế độ dùng chung. Quy tắc macro và con trỏ vẫn áp dụng theo ứng dụng.
- **Gõ tắt & macro → Xuất…** lưu tất cả mẫu, gồm mẫu đang tắt, vào một tệp JSON không mã hoá. **Nhập…** kiểm tra tệp trước khi lưu. Khi trùng từ tắt, chọn giữ mẫu cũ hoặc thay mẫu trùng. Tệp có hai từ tắt giống nhau, kể cả khác hoa thường, sẽ bị từ chối. Giới hạn 4 MiB cho tệp và danh sách sau khi gộp.
- **Cập nhật** kiểm tra GitHub mỗi ngày khi Studio đang chạy. Có thể kiểm tra ngay, tắt nhận bản thử nghiệm hoặc bật tự tải và cài. Xem [cách cập nhật](#cập-nhật-tự-động).

Ví dụ tệp JSON có thể nhập vào Studio

```json
{
  "version": 1,
  "macros": [
    {"trigger": "xch", "body": "Xin chào bạn!", "enabled": true, "trailingSpace": true},
    {"trigger": "ghc", "body": "Ghi chú {{date}} · {{time}}{{newline}}", "enabled": true, "trailingSpace": false}
  ]
}
```

## Cài đặt và gõ tắt

Mở **VI/EN → Cài đặt NhipKey…** hoặc nhấn **⌘,** trong NhipKey Studio. **Cài đặt chung** cho phép chọn Telex hoặc VNI mặc định. Kiểu gõ riêng đã chọn trong từng ứng dụng vẫn được ưu tiên khi bật **Ghi nhớ theo ứng dụng**.

- **Phím tắt** cho phép chọn Ctrl + Shift, Ctrl + Option hoặc Option + Shift. Có thể thêm Space hoặc một phím A–Z theo vị trí bàn phím Mỹ. Ví dụ, chọn Ctrl + Shift rồi thêm V để chuyển VI/EN bằng **Ctrl + Shift + V**. Nếu macOS hoặc ứng dụng giữ tổ hợp đó, hãy chọn tổ hợp khác. Bấm **Mặc định** để trở về Ctrl + Shift.
- **Gõ tắt & macro** cho phép thêm, sửa, tìm, bật tắt từng mẫu hoặc xoá. Danh sách ban đầu trống. Chọn **Thử mẫu ghi chú → Lưu**. Trong TextEdit, bật VI, gõ `ghc` rồi nhấn **Space** để chèn ngày, giờ và xuống dòng.
- Khi tạo mẫu mới, dùng 2–32 chữ cái A–Z cho từ tắt. Bộ gõ so khớp các phím gốc, không phân biệt hoa thường. Chọn EN nếu Telex làm đổi từ tắt khi nhập trong Studio. Mỗi mẫu chứa tối đa 8.192 byte UTF-8. Có thể bỏ khoảng trắng cuối mẫu.

| Từ tắt gợi ý | Nội dung | Ví dụ kết quả |
| --- | --- | --- |
| `xch` | `Xin chào bạn!` | Xin chào bạn! |
| `hen` | `Hẹn gặp lúc {{time}} ngày {{date}}` | Hẹn gặp lúc 09:30 ngày 15/12/2026 |
| `cky` | `Trân trọng,{{newline}}Nhóm NhipKey` | Trân trọng,<br>Nhóm NhipKey |

Gõ từ tắt đứng riêng ở đầu lượt nhập hoặc sau khoảng trắng. **Esc** trước **Space** giữ nguyên phím gốc. Chỉ Space thường mới mở rộng mẫu. Mẫu được ưu tiên trước từ điển và chỉ chèn văn bản một lần. Ngày và giờ lấy theo máy khi bạn gõ. NhipKey không mở rộng mẫu ở EN, trong Studio, Terminal, iTerm2 và Ghostty. Với terminal tích hợp trong IDE, nên dùng EN vì bộ gõ chỉ nhận diện được ứng dụng.

## Chọn chế độ gõ

Nhấp **VI** hoặc **EN** trên thanh menu khi đang dùng ứng dụng cần chỉnh. Chọn một trong ba chế độ sẽ bật tiếng Việt. NhipKey ghi nhớ lựa chọn theo ứng dụng nếu bạn giữ thiết lập mặc định.

| Chế độ | Mặc định khi chưa tuỳ chỉnh | Khi nào nên dùng |
| --- | --- | --- |
| **Smart Bilingual** | Chrome, TextEdit và các ứng dụng thông thường | Gõ `Minhf ddax fix bug, banj review giups nhes!` để viết **Mình đã fix bug, bạn review giúp nhé!** |
| **Developer Mode** | VS Code, Xcode, các IDE JetBrains, Cursor, Sublime Text 4 và Zed | Giữ từ khoá, tên biến và đường dẫn. Ví dụ `os user_id fooBar as POST // chaof banj` thành **os user_id fooBar as POST // chào bạn**. |
| **Thuần Việt** | Word và Pages | Dùng cách gõ của v0.3.0, bỏ qua từ điển song ngữ. |

Terminal, iTerm2 và Ghostty bắt đầu ở **EN** nếu chưa có thiết lập riêng. Nhấn **Ctrl + Shift** để chuyển sang tiếng Việt với Developer Mode.

- **Esc** giữ nguyên từ đang gõ. Trong hai chế độ song ngữ, nhấn **Shift + Space** trước khi kết thúc từ để ép chuyển dấu tiếng Việt. Ví dụ, gõ `as` rồi nhấn **Shift + Space** để viết **á** và thêm khoảng trắng.
- Giữ **Fn** khi gõ để tạm dùng tiếng Anh nếu macOS chuyển phím này đến bộ gõ. Có thể tắt trong menu **VI/EN**.
- Trong **Gõ thử**, chọn một từ trong danh sách **Từ** dưới kết quả. Chọn **Luôn giữ nguyên**, **Luôn gõ tiếng Việt** hoặc **Bỏ**. Các nút này lưu ngay trên máy. Ví dụ, để viết “as is” sau một từ tiếng Việt, lưu cả hai từ bên **Luôn giữ nguyên**. Muốn viết “á” kể cả sau từ tiếng Anh, chuyển `as` sang **Luôn gõ tiếng Việt**.
- Trong **Từ điển cá nhân**, nhập nhiều từ rồi bấm **Lưu**. Dùng phím gốc, mỗi từ tối đa 32 phím, phân cách bằng dấu phẩy, khoảng trắng hoặc xuống dòng. Hai danh sách dùng chung cho Telex và VNI, không phân biệt hoa thường. Một từ chỉ thuộc một danh sách. Chế độ Thuần Việt bỏ qua cả hai. Đường dẫn, địa chỉ và tên biến có dấu gạch dưới được ưu tiên giữ nguyên khi nhận diện được.
- **Gõ thử → Sao chép ca lỗi…** cho xem trước ví dụ, chế độ gõ và kết quả. Dùng ví dụ giả lập. Đọc lại nội dung trước khi sao chép rồi tự dán vào [mẫu báo lỗi](https://github.com/18c11003/NhipKey/issues/new?template=typing.yml).

### Cập nhật tự động

1. Đặt ứng dụng tại `~/Applications/NhipKey Studio.app`. Nếu dùng bản trước 0.7.0, thoát Studio cũ, giữ bản sao ứng dụng cũ rồi thay bằng Studio mới và chọn **Cập nhật bộ gõ** một lần.
2. Mở **Studio → Cập nhật**. Mặc định Studio tự kiểm tra khi đến hạn, có nhận bản thử nghiệm và chỉ cài khi bấm **Tải và cài**. Bật **Tự tải và cài bản cập nhật đã ký** để tự cài. Không có dịch vụ cập nhật chạy riêng khi đã thoát Studio.
3. Studio chọn phiên bản mới hơn từ các bản phát hành có ZIP và chữ ký `.sig`. Ứng dụng kiểm tra chữ ký Ed25519 của ZIP trước khi giải nén, đối chiếu phiên bản và định danh, rồi sao lưu tại `~/Library/Application Support/NhipKey/Backups/`. Nếu đã cài bộ gõ, Studio cập nhật cả hai ứng dụng. Đóng và mở lại Studio. Lưu công việc và đăng xuất rồi đăng nhập lại để khởi động bộ gõ mới.

Chữ ký cập nhật thuộc dự án. Gói vẫn ký ad hoc trên macOS và chưa được Apple công chứng. Nếu cần khôi phục, chọn ABC, thoát Studio, lấy lại Studio từ thư mục sao lưu và dùng **Cập nhật bộ gõ** trong phiên bản đó. Cấu hình cá nhân được lưu riêng.

### Chuyển nhanh giữa tiếng Việt và tiếng Anh

Giữ **NhipKey** làm nguồn nhập, đặt con trỏ vào ô đang viết, nhấn **Ctrl + Shift** rồi thả cả hai phím. Nhấn lại để chuyển về. Với Telex, gõ `tieengs` sẽ ra **tiếng** khi thanh menu hiện **VI** và giữ nguyên **tieengs** khi hiện **EN**. Dùng thêm phím khác trong tổ hợp sẽ huỷ thao tác chuyển.

Nhấp **VI** hoặc **EN** ở góc trên bên phải để bật, tắt tiếng Việt hoặc đổi kiểu gõ. Chọn **Telex** hoặc **VNI** sẽ bật lại tiếng Việt. Bạn cũng có thể mở các tuỳ chọn này từ menu nguồn nhập macOS. Nếu thấy **–**, bấm vào đó rồi chọn **Chọn NhipKey**.

**Ghi nhớ theo ứng dụng** mặc định bật. Ví dụ, chọn **EN** trong VS Code và **VI · Telex** trong Chrome. Mỗi lần quay lại, NhipKey dùng chế độ và kiểu gõ đã chọn riêng cho ứng dụng đó. Tắt mục này để dùng chung một thiết lập. Nếu có xung đột phím tắt, bỏ chọn **Phím tắt Ctrl + Shift**.

### Khi đang viết

- **Delete** hoàn tác từng phím gốc. Trong chế độ Thuần Việt, với `as` → **á**, nhấn Delete một lần để trở về **a**.
- **Dấu kiểu mới** chuyển giữa **hòa, thủy** và **hoà, thuỷ**.
- **Khôi phục từ sai cấu trúc** trả lại chuỗi gốc khi kết thúc một từ không khớp quy tắc âm tiết. Tắt mục này nếu hay viết tên riêng hoặc từ mượn.

| Phím | Sắc, huyền, hỏi, ngã, nặng | Bỏ dấu thanh | Đổi chữ |
| --- | --- | --- | --- |
| Telex | `s f r x j` | `z` | `aa aw dd ee oo ow uw` |
| VNI | `1 2 3 4 5` | `0` | `a6 a8 d9 e6 o6 o7 u7` |

**Gỡ bộ gõ** bằng cách chọn ABC rồi mở **Cài đặt chung → ⋯ → Gỡ bộ gõ…** trong Studio. Xác nhận đưa bộ gõ vào Thùng rác. Nếu macOS vẫn đang dùng NhipKey, hãy bỏ nó khỏi danh sách nguồn nhập trước khi thử lại. Studio và tuỳ chọn cá nhân được giữ lại.

## Dữ liệu và giới hạn

- [Bộ gõ](../Sources/InputMethod) dùng vùng soạn thảo tạm của macOS. Tối đa 32 phím mỗi lượt, không ghi nhật ký nội dung, không cài bộ nghe phím toàn hệ thống và không dùng mạng. UserDefaults lưu tuỳ chọn, mã định danh ứng dụng có thiết lập riêng cùng từ điển và macro do bạn tự nhập. Không lưu mật khẩu hoặc dữ liệu nhạy cảm trong mẫu.
- [Studio](../Sources/Studio) xử lý nội dung ngay trong cửa sổ. App chỉ ghi clipboard khi bạn bấm Sao chép. Trình cập nhật kết nối GitHub để lấy danh sách phát hành, chữ ký và gói cài. Có thể tắt kiểm tra tự động. Studio không gửi văn bản, macro hay danh sách ứng dụng trong yêu cầu cập nhật.
- Một số ứng dụng có thể gạch chân từ đang soạn hoặc xử lý vùng soạn thảo khác TextEdit. Hai chế độ song ngữ dùng [từ vựng chọn lọc và quy tắc cục bộ](../Sources/Core/Bilingual.swift). Bộ gõ chỉ ghi nhớ loại ngôn ngữ của từ trước và trạng thái đường dẫn trong phiên nhập. Từ ngắn, tên riêng hoặc phần đầu của địa chỉ trước dấu chấm có thể bị nhận sai. Developer Mode không đọc mã nguồn hay phân tích cú pháp IDE. Với lệnh cần giữ chính xác, chọn **EN**. Hiện chỉ xuất Unicode, chưa có chuyển mã văn bản cũ.

## Build tại máy

Cần Xcode Command Line Tools với Swift 5.9 trở lên. Không có thư viện bên thứ ba.

```sh
git clone https://github.com/18c11003/NhipKey.git
cd NhipKey
./scripts/build.sh
open "dist/NhipKey Studio.app"
```

Script build hai app Universal trong `dist/`, ký ad hoc và kiểm tra chữ ký. Chọn **Cài bộ gõ** trong Studio. Để tạo ZIP từ một commit sạch, chạy `./scripts/package.sh`.

Chạy `./scripts/dmg.sh` sau khi đóng gói để tạo DMG từ ZIP cùng commit. DMG dùng cho lần cài đầu. Trình cập nhật tải ZIP đã ký.

### Ký bản phát hành

Bước này dành cho người phát hành. Bản build thông thường không cần khoá riêng. Trên máy phát hành, `swift scripts/SignUpdate.swift --init` tạo hoặc đọc khoá riêng trong thư mục Application Support của tài khoản và in khoá công khai. Bảo quản bản sao khoá riêng an toàn. Khi phát hành bản phân nhánh, thay `Resources/UpdateKey.txt` bằng khoá công khai của mình và đổi địa chỉ kho phát hành trong `UpdatePackage.swift` trước khi build.

Sau khi đóng gói, chạy `swift scripts/SignUpdate.swift dist/NhipKey-0.9.0-macOS.zip` với số phiên bản tương ứng. Đăng ZIP, tệp `.zip.sha256` và `.zip.sig` cùng một bản phát hành có tag dạng `vX.Y.Z`. Không đóng gói lại ZIP sau khi ký.
