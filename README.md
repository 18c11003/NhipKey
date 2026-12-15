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

Bản 0.1.0 ký ad hoc, chưa có chữ ký Developer ID hoặc công chứng của Apple. macOS có thể chặn app tải từ mạng. Nếu gặp tình huống này, hãy [build tại máy](#build-tại-máy) sau khi kiểm tra mã nguồn. Giữ nguyên các cơ chế bảo vệ của macOS.

## Dùng trong ứng dụng khác

1. Trong Finder, nhấn **⌘⇧G**, nhập `~/Library/Input Methods/` và chép **NhipKey.app** vào thư mục này. Chỉ chép bộ gõ, giữ Studio ở ngoài.
2. Đăng xuất rồi đăng nhập lại sau khi lưu công việc. Vào **Cài đặt hệ thống → Bàn phím → Nhập văn bản → Sửa → +**. Tìm **NhipKey** trong nhóm **Tiếng Việt** và thêm vào danh sách.
3. Chọn **NhipKey** trên menu nguồn nhập. Thử `tieengs Vieetj` trong TextEdit. Chọn **Telex** hoặc **VNI** từ menu này. Tuỳ chọn của Studio chỉ ảnh hưởng tới cửa sổ gõ thử.

### Khi đang viết

- **Delete** hoàn tác từng phím gốc. Với `as` → **á**, nhấn Delete một lần để trở về **a**.
- **Esc** chốt nguyên văn từ đang gõ. Chọn **Gõ nguyên văn** trong menu để bỏ qua xử lý cho riêng ứng dụng hiện tại, chẳng hạn Terminal.
- **Dấu kiểu mới** chuyển giữa **hòa, thủy** và **hoà, thuỷ**.
- **Khôi phục từ sai cấu trúc** trả lại chuỗi gốc khi kết thúc một từ không khớp quy tắc âm tiết. Tắt mục này nếu hay viết tên riêng hoặc từ mượn.

| Phím | Sắc, huyền, hỏi, ngã, nặng | Bỏ dấu thanh | Đổi chữ |
| --- | --- | --- | --- |
| Telex | `s f r x j` | `z` | `aa aw dd ee oo ow uw` |
| VNI | `1 2 3 4 5` | `0` | `a6 a8 d9 e6 o6 o7 u7` |

**Gỡ bộ gõ** bằng cách chọn ABC, loại NhipKey khỏi danh sách nguồn nhập, đưa `NhipKey.app` trong thư mục trên vào Thùng rác và đăng xuất, đăng nhập lại.

## Dữ liệu và giới hạn

- [Bộ gõ](Sources/InputMethod) dùng vùng soạn thảo tạm của macOS. Tối đa 32 phím mỗi lượt, không ghi nhật ký nội dung, không cài bộ nghe phím toàn hệ thống và không dùng mạng. Các tuỳ chọn và mã định danh ứng dụng gõ nguyên văn lưu trong UserDefaults.
- [Studio](Sources/Studio) xử lý nội dung ngay trong cửa sổ. App chỉ ghi clipboard khi bạn bấm Sao chép.
- Một số ứng dụng có thể gạch chân từ đang soạn hoặc xử lý vùng soạn thảo khác TextEdit. Việc nhận dạng tiếng Anh dựa trên quy tắc, có thể sai với từ ngắn. Bản đầu chỉ xuất Unicode, chưa có macro hay chuyển mã văn bản cũ.

## Build tại máy

Cần Xcode Command Line Tools với Swift 5.9 trở lên. Không có thư viện bên thứ ba.

```sh
git clone https://github.com/18c11003/NhipKey.git
cd NhipKey
./scripts/build.sh
open "dist/NhipKey Studio.app"
```

Script build hai app Universal trong `dist/`, ký ad hoc và kiểm tra chữ ký. Bạn tự thêm nguồn nhập theo hướng dẫn ở trên.

## Cùng cải thiện NhipKey

Nếu gặp lỗi, hãy gửi [một ví dụ tối giản](https://github.com/18c11003/NhipKey/issues/new/choose) kèm chuỗi phím, kết quả mong muốn, ứng dụng và phiên bản macOS. Dùng ví dụ giả lập, tránh đưa dữ liệu riêng tư vào issue công khai. Nếu bộ gõ giúp bạn viết tiếng Việt dễ hơn, hãy tặng dự án một ⭐.

Cảm ơn [OpenKey của Mai Vũ Tuyên](https://github.com/tuyenvm/OpenKey) và [open-key.org](https://open-key.org/) đã gợi ý các tình huống sử dụng. NhipKey có bộ xử lý Swift độc lập và dùng [InputMethodKit](https://developer.apple.com/documentation/inputmethodkit) của Apple.

## Giấy phép

NhipKey được phát hành theo [GNU GPL phiên bản 3](LICENSE) (`GPL-3.0-only`), không kèm bảo hành trong phạm vi luật cho phép. Bạn có quyền sửa đổi và phân phối lại theo giấy phép này. Xem [thông báo bản quyền và nguồn tham khảo](NOTICE.txt). Mỗi ZIP do dự án phát hành kèm mã nguồn và script build trong thư mục `Source/`.
