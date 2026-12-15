![NhipKey — Bộ gõ tiếng Việt cho macOS](docs/banner.svg)

# NhipKey

**Gõ xen tiếng Việt và tiếng Anh trên Mac, giữ nguyên lệnh và tên biến.** Hỗ trợ Telex và VNI, không cần cấp quyền Trợ năng hay Theo dõi đầu vào. NhipKey là nguồn nhập viết bằng Swift và InputMethodKit. Bạn có thể thử trước trong NhipKey Studio mà chưa cần đổi bàn phím.

[**Tải bản thử nghiệm**](https://github.com/18c11003/NhipKey/releases) · [English guide](docs/EN.md) · [Báo lỗi gõ dấu](https://github.com/18c11003/NhipKey/issues/new/choose) · [Build trên macOS](https://github.com/18c11003/NhipKey/actions/workflows/build.yml)

| Telex | VNI | Kết quả |
| --- | --- | --- |
| `Minhf ddax fix bug` | `Mi2nh d9a4 fix bug` | Mình đã fix bug |
| `Tooi yeeu tieengs Vieetj!` | `To6i ye6u tie61ng Vie65t!` | Tôi yêu tiếng Việt! |
| `dduowngf` | `d9uo72ng` | đường |
| `Nguyeexn` | `Nguye64n` | Nguyễn |
| `buooir sangs` | `buo63i sa1ng` | buổi sáng |

## Mới trong v0.7.0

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

- **Esc** giữ nguyên từ đang gõ. Trong hai chế độ mới, nhấn **Shift + Space** trước khi kết thúc từ để ép chuyển dấu tiếng Việt. Ví dụ, gõ `as` rồi nhấn **Shift + Space** để viết **á** và thêm khoảng trắng.
- Giữ **Fn** khi gõ để tạm dùng tiếng Anh nếu macOS chuyển phím này đến bộ gõ. Có thể tắt trong menu **VI/EN**.
- Mở **NhipKey Studio → Từ điển cá nhân**, nhập từ cần giữ nguyên bằng phím gốc rồi chọn **Lưu**. Chuyển sang ứng dụng khác và quay lại để bộ gõ đọc danh sách. Danh sách áp dụng cho cả hai chế độ mới, không phân biệt chữ hoa và chữ thường.

## Thử trong một phút

1. Tải ZIP cho **macOS 13+** (Apple Silicon và Intel) ở [Releases](https://github.com/18c11003/NhipKey/releases), giải nén và mở **NhipKey Studio.app**.
2. Chọn **ABC** trên thanh menu macOS. Tạm dừng bộ gõ khác để tránh xử lý hai lần.
3. Trong Studio, mở **Gõ thử**, chọn Telex hoặc VNI rồi bấm **Ví dụ**. Sửa ô trên và xem kết quả ở ô dưới. **Sao chép** sẽ ghi kết quả vào clipboard.

Bản thử nghiệm ký ad hoc, chưa có chữ ký Developer ID hoặc công chứng của Apple. macOS có thể chặn app tải từ mạng. Nếu gặp tình huống này, hãy [build tại máy](#build-tại-máy) sau khi kiểm tra mã nguồn. Giữ nguyên các cơ chế bảo vệ của macOS.

## Dùng trong ứng dụng khác

1. Mở **NhipKey Studio.app** và nhấn **Cài bộ gõ**. Studio kiểm tra gói đi kèm, chép vào `~/Library/Input Methods/` và đăng ký cho tài khoản hiện tại. Không cần mật khẩu quản trị.
2. Nếu thấy **Cần thêm nguồn nhập**, chọn **Mở Bàn phím… → Nhập văn bản → Sửa → +**. Tìm **NhipKey** trong nhóm **Tiếng Việt**, rồi chọn **Thêm**. Nếu NhipKey chưa xuất hiện, hãy lưu công việc và đăng xuất rồi đăng nhập lại.
3. Chọn **NhipKey** trên menu nguồn nhập và chọn **Telex** hoặc **VNI**. Nếu ứng dụng đang mở vẫn hiện phím gốc, chọn lại NhipKey và mở lại ứng dụng sau khi lưu. Tuỳ chọn trong mục **Gõ thử** chỉ áp dụng cho phần xem trước.

### Cập nhật tự động

1. Đặt ứng dụng tại `~/Applications/NhipKey Studio.app`. Nếu dùng bản trước 0.7.0, thoát Studio cũ, mở Studio mới và chọn **Cập nhật bộ gõ** một lần.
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

## Đã thử trên Mac

### v0.7.0 · Apple Silicon

Đã gửi phím tự động qua bộ gõ đang cài trên máy, trong các cửa sổ thử riêng. Trên cả ba ứng dụng, VNI `tie61ng Vie65t cha2o ba5n` cho **tiếng Việt chào bạn**. Một mẫu lời chào xuất và nhập lại bằng mã xử lý JSON đã mở rộng đúng trên cả ba.

| Ứng dụng | Phạm vi đã thử |
| --- | --- |
| Chrome 159 | Telex, VNI, chuyển ô bằng Tab, sửa dấu, xuống dòng trong vùng soạn thảo có định dạng và ba lần câu song ngữ với khoảng nghỉ đặt ở 12 ms mỗi phím. |
| Word 16.115.3 | Telex, VNI và macro trong Search. Word chỉ cho xem nên chưa kiểm tra được phần thân tài liệu. |
| VS Code 1.150 | Khắc phục mất chữ đầu khi kiểm tra vùng soạn trên từng phím. Đã so khớp nội dung tệp hai dòng gồm tên biến, chú thích và tiếng Việt ở 12 và 38 ms mỗi phím. |

Chrome và Word kiểm tra vị trí con trỏ khi gõ tiếp. VS Code kiểm tra khi sửa, chốt hoặc sau khoảng nghỉ để tránh dùng thông tin vị trí chưa kịp cập nhật. Có thể tắt kiểm tra bổ sung trong **Ứng dụng** nếu cần. Chưa thử trên máy Intel. Các khoảng nghỉ là cấu hình của công cụ thử, không phải số đo độ trễ bộ gõ.

### v0.6.0 · Apple Silicon

- **Studio** đã thử chuyển Telex/VNI, đặt phím thêm, khôi phục Ctrl + Shift, mở Cài đặt bằng ⌘, và tạo, lưu, mở lại, sửa, xoá macro.
- **Chrome** chuyển VI → EN → VI bằng Ctrl + Shift + V. Mẫu `ghc` mở rộng ngày giờ và xuống dòng ở VI. EN, Esc và các chuỗi `x@ghc`, `x_ghc`, `/ghc` giữ nguyên. Lượt thử lại sau khi sửa mẫu thành lời chào bị gián đoạn khi đổi cửa sổ.
- **TextEdit** nhận đúng mẫu ngày giờ theo xác nhận khi gõ bằng bàn phím thật. Lượt tự động hiện phím gốc. Chưa thử lại Word, VS Code hoặc máy Intel với bản này.
- **Mô phỏng** qua 438 kiểm tra về phím tắt, macro và ứng dụng, 51.000 tổ hợp dấu, 13 tình huống vùng chọn và 189 ca hồi quy. Lượt chạy 1.083.600 sự kiện khớp các câu mẫu.

### v0.5.0 · Apple Silicon

- **Chrome 159** khớp câu Telex lặp 6 lần (324 phím), chèn giữa câu có emoji, sửa dấu bằng Delete và xuống dòng trong vùng soạn thảo định dạng. Có một lần thiếu chữ đầu sau Tab trong quá trình thử. Năm lượt liên tiếp trên bản cuối đều đúng. ⌘A khi đang soạn từ hoạt động trên bàn phím thật, còn lượt tự động có lúc chỉ chốt từ. Nếu chưa thấy vùng chọn, nhấn lại ⌘A trước khi gõ tiếp.
- **TextEdit** cho `tieengs Vieetj` → **tiếng Việt** trên bàn phím thật. Công cụ tự động có lần chỉ hiện phím gốc trong TextEdit và Pages. Chưa xác minh Pages bằng bàn phím thật hoặc thử lại Word và VS Code trên bản này.
- **Kiểm tra mô phỏng** gồm 13 tình huống thay đổi vùng chọn, sửa từ và chốt lặp, 51.000 tổ hợp chữ, dấu, thứ tự phím và kiểu viết hoa, cùng 189 ca hồi quy. So sánh với v0.4.0 trên 100.000 chuỗi tạo tự động trong chế độ Thuần Việt cho kết quả trùng nhau cả khi đang gõ và sau khi chốt. Phép so sánh này chỉ kiểm tra thay đổi hành vi.

| Xử lý một phím trong mô phỏng | v0.4.0 | v0.5.0 |
| --- | ---: | ---: |
| Trung bình | 983 ns | 554 ns |
| Phân vị 95 | 1.750 ns | 1.125 ns |
| Phân vị 99 | 2.084 ns | 1.292 ns |

Số liệu là trung vị của ba lượt mỗi bản, chạy xen kẽ trên cùng Mac với Swift `-O -whole-module-optimization`. Mỗi lượt lặp 11 câu Telex/VNI 3.600 lần, luân phiên ba chế độ, tổng cộng 1.083.600 sự kiện và không sai câu nào trong tập mẫu. Đo lời gọi xử lý sự kiện đã tạo sẵn, gồm tra cứu thiết lập và ứng dụng nhận chữ giả lập trong cùng tiến trình. Giao tiếp giữa các tiến trình, thời gian ứng dụng hiển thị chữ và xử lý bàn phím vật lý nằm ngoài phép đo.

### Kết quả trước đây

Ở **v0.4.0**, đã thử trên Apple Silicon với TextEdit (câu song ngữ, email, Shift + Space, Esc), Chrome (ô văn bản và vùng soạn thảo định dạng), VS Code (tên biến, từ khoá và chú thích) và Studio (Telex, VNI và từ điển cá nhân). Lúc đầu TextEdit và VS Code hiển thị phím gốc trong lượt nhập tự động. Lượt thử sau khi đặt lại tiêu điểm cho kết quả đúng.

Bản 0.2.0 xử lý từng phím mới dựa trên phần từ đã gõ. Ví dụ, cả `ruouwj` và `ruou75` đều cho **rượu** khi phím dấu móc đến sau cả cụm nguyên âm.

| Ứng dụng | Kết quả trên Apple Silicon |
| --- | --- |
| Chrome 159 | Đúng câu mẫu Telex và VNI trong ô văn bản. Đã thử Delete, Esc và dấu câu trong vùng soạn thảo định dạng. |
| VS Code 1.142 | Sau khi mở lại, cả hai kiểu gõ cho tệp UTF-8 khớp từng ký tự, kể cả xuống dòng và sửa dấu. |
| Word 16.115.3 | Đúng câu mẫu Telex và VNI trong ô Search. Word ở chế độ chỉ xem nên chưa xác minh phần thân tài liệu. |

Mỗi lượt gõ liên tục 162 phím, tương ứng ba lần câu “đường phố cứu lưu hươu rượu tiếng việt”. Lần đầu sau khi thêm nguồn nhập, VS Code và Word vẫn hiện phím gốc. Kết quả trên ghi nhận sau khi mở lại VS Code và lấy lại tiêu điểm trong Word. Các lượt này chưa bao phủ mọi trình soạn thảo hoặc máy Intel.

## Dữ liệu và giới hạn

- [Bộ gõ](Sources/InputMethod) dùng vùng soạn thảo tạm của macOS. Tối đa 32 phím mỗi lượt, không ghi nhật ký nội dung, không cài bộ nghe phím toàn hệ thống và không dùng mạng. UserDefaults lưu tuỳ chọn, mã định danh ứng dụng có thiết lập riêng cùng từ điển và macro do bạn tự nhập. Không lưu mật khẩu hoặc dữ liệu nhạy cảm trong mẫu.
- [Studio](Sources/Studio) xử lý nội dung ngay trong cửa sổ. App chỉ ghi clipboard khi bạn bấm Sao chép. Trình cập nhật kết nối GitHub để lấy danh sách phát hành, chữ ký và gói cài. Có thể tắt kiểm tra tự động. Studio không gửi văn bản, macro hay danh sách ứng dụng trong yêu cầu cập nhật.
- Một số ứng dụng có thể gạch chân từ đang soạn hoặc xử lý vùng soạn thảo khác TextEdit. Hai chế độ mới dùng [từ vựng chọn lọc và quy tắc cục bộ](Sources/Core/Bilingual.swift). Bộ gõ chỉ ghi nhớ loại ngôn ngữ của từ trước và trạng thái đường dẫn trong phiên nhập. Từ ngắn, tên riêng hoặc phần đầu của địa chỉ trước dấu chấm có thể bị nhận sai. Developer Mode không đọc mã nguồn hay phân tích cú pháp IDE. Với lệnh cần giữ chính xác, chọn **EN**. Hiện chỉ xuất Unicode, chưa có chuyển mã văn bản cũ.

## Build tại máy

Cần Xcode Command Line Tools với Swift 5.9 trở lên. Không có thư viện bên thứ ba.

```sh
git clone https://github.com/18c11003/NhipKey.git
cd NhipKey
./scripts/build.sh
open "dist/NhipKey Studio.app"
```

Script build hai app Universal trong `dist/`, ký ad hoc và kiểm tra chữ ký. Chọn **Cài bộ gõ** trong Studio. Để tạo ZIP từ một commit sạch, chạy `./scripts/package.sh`.

### Ký bản phát hành

Bước này dành cho người phát hành. Bản build thông thường không cần khoá riêng. Trên máy phát hành, `swift scripts/SignUpdate.swift --init` tạo hoặc đọc khoá riêng trong thư mục Application Support của tài khoản và in khoá công khai. Bảo quản bản sao khoá riêng an toàn. Khi phát hành bản phân nhánh, thay `Resources/UpdateKey.txt` bằng khoá công khai của mình và đổi địa chỉ kho phát hành trong `UpdatePackage.swift` trước khi build.

Sau khi đóng gói, chạy `swift scripts/SignUpdate.swift dist/NhipKey-0.7.0-macOS.zip` với số phiên bản tương ứng. Đăng ZIP, tệp `.zip.sha256` và `.zip.sig` cùng một bản phát hành có tag dạng `vX.Y.Z`. Không đóng gói lại ZIP sau khi ký.

## Cùng cải thiện NhipKey

Nếu gặp lỗi, hãy gửi [một ví dụ tối giản](https://github.com/18c11003/NhipKey/issues/new/choose) kèm chuỗi phím, kết quả mong muốn, ứng dụng và phiên bản macOS. Dùng ví dụ giả lập, tránh đưa dữ liệu riêng tư vào issue công khai. Nếu bộ gõ giúp bạn viết tiếng Việt dễ hơn, hãy tặng dự án một ⭐.

Cảm ơn [OpenKey của Mai Vũ Tuyên](https://github.com/tuyenvm/OpenKey) và [open-key.org](https://open-key.org/) đã gợi ý các tình huống sử dụng. NhipKey có bộ xử lý Swift độc lập và dùng [InputMethodKit](https://developer.apple.com/documentation/inputmethodkit) của Apple.

## Giấy phép

NhipKey được phát hành theo [GNU GPL phiên bản 3](LICENSE) (`GPL-3.0-only`), không kèm bảo hành trong phạm vi luật cho phép. Bạn có quyền sửa đổi và phân phối lại theo giấy phép này. Xem [thông báo bản quyền và nguồn tham khảo](NOTICE.txt). Mỗi ZIP do dự án phát hành kèm mã nguồn và script build trong thư mục `Source/`.
