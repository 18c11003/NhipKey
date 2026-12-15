# NhipKey · Bộ gõ tiếng Việt cho macOS

**Viết “mình fix bug” và “user_id // chào bạn” mà không phải đổi bàn phím giữa câu.** NhipKey dùng Swift và InputMethodKit, hỗ trợ Telex, VNI và ghi nhớ lựa chọn theo từng ứng dụng.

[**↓ Tải NhipKey 0.8.0 cho Mac**](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/NhipKey-0.8.0-macOS.zip) · [Ghi chú phát hành và SHA‑256](https://github.com/18c11003/NhipKey/releases/tag/v0.8.0) · [English guide](docs/EN.md) · [GitHub Actions](https://github.com/18c11003/NhipKey/actions/workflows/build.yml)

macOS 13+ · Apple Silicon và Intel · Bộ gõ hoạt động ngoại tuyến · Không yêu cầu Trợ năng hay Theo dõi đầu vào

> **Bản thử nghiệm** có chữ ký ad hoc và chữ ký cập nhật Ed25519 của dự án. Chưa có Developer ID hoặc công chứng Apple. Nếu macOS chặn bản tải về, bạn có thể [kiểm tra mã và build tại máy](docs/GUIDE.md#build-tại-máy). Hãy giữ nguyên các cơ chế bảo vệ của macOS.

<p align="center">
  <img width="625" src="https://github.com/18c11003/NhipKey/releases/download/v0.8.0/demo.gif" alt="15 giây trong Gõ thử của Studio, từ minhf fix bug đến chú thích mã nguồn và VNI">
</p>

## Bắt đầu

1. Giải nén ZIP, mở **NhipKey Studio.app → Bắt đầu**. Chọn **Đặt vào Applications** nếu cần, thoát rồi mở bản trong `~/Applications`. Đã dùng v0.7.0? Mở **Cập nhật** trong Studio hiện tại để nâng cấp.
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
- **Tuỳ chỉnh từng ứng dụng** trong **Ứng dụng**. Ví dụ, dùng Smart Bilingual cho Chrome, Thuần Việt cho Word và Developer Mode cho VS Code. Terminal, iTerm2 và Ghostty mặc định EN khi bật ghi nhớ. **Chọn EN trước khi nhập lệnh trong terminal tích hợp của VS Code.** Một số phím có thể bị mất khi dùng VI ở đó.

| Bắt đầu | Ứng dụng | Gõ tắt và macro |
| :---: | :---: | :---: |
| ![Kiểm tra cài đặt](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/setup.png) | ![Cấu hình từng app](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/apps.png) | ![Mẫu ghi chú và lịch hẹn](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/macros.png) |

[Hướng dẫn đầy đủ](docs/GUIDE.md) · [Cập nhật và khôi phục](docs/GUIDE.md#cập-nhật-tự-động) · [Kết quả thử trên Mac](docs/COMPATIBILITY.md) · [Gỡ bộ gõ](docs/GUIDE.md#khi-đang-viết)

## Quyền riêng tư và phản hồi

Bộ gõ không ghi nhật ký phím. Từ điển và macro nằm trên máy. Studio có thể kiểm tra bản phát hành trên GitHub mỗi ngày khi đang chạy. Bạn có thể tắt trong **Cập nhật**. [Chi tiết dữ liệu và giới hạn](docs/GUIDE.md#dữ-liệu-và-giới-hạn).

Nếu gặp lỗi, hãy tạo ví dụ giả trong **Gõ thử → Sao chép ca lỗi…**, đọc lại, bổ sung kết quả mong muốn và dán vào [mẫu báo lỗi](https://github.com/18c11003/NhipKey/issues/new?template=typing.yml). Studio không tự gửi báo cáo. Dự án đang cần thêm kết quả từ máy Intel và phần soạn thảo của Word.

Nếu đã gõ được câu đầu tiên và thấy NhipKey hữu ích, bạn có thể **⭐ Star** để giúp người dùng Mac khác tìm thấy dự án.

Cảm ơn [OpenKey của Mai Vũ Tuyên](https://github.com/tuyenvm/OpenKey) và [open-key.org](https://open-key.org/) đã gợi ý các tình huống sử dụng. NhipKey có bộ xử lý Swift độc lập và dùng [InputMethodKit](https://developer.apple.com/documentation/inputmethodkit) của Apple.

## Giấy phép

NhipKey được phát hành theo [GNU GPL phiên bản 3](LICENSE) (`GPL-3.0-only`), không kèm bảo hành trong phạm vi luật cho phép. Bạn có quyền sửa đổi và phân phối lại theo giấy phép này. Xem [thông báo bản quyền và nguồn tham khảo](NOTICE.txt). Mỗi ZIP do dự án phát hành kèm mã nguồn và script build trong thư mục `Source/`.
